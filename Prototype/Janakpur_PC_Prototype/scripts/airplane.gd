extends CharacterBody3D
## Arcade-Style Civilian Single-Engine Airplane Controller (Phase 23).
## Controls: W/S throttle, A/D roll (ground steer), Arrow Up/Down pitch,
## Arrow Left/Right yaw, Space ground brake, E enter/exit (ground only), R reset.

const AirplaneMeshBuilder := preload("res://scripts/airplane_mesh_builder.gd")
const AirplaneAudioScript := preload("res://scripts/audio/airplane_audio.gd")

@export_group("Flight Physics")
@export var max_speed_ms: float = 58.0        # ~208 km/h
@export var takeoff_speed_ms: float = 23.0    # ~83 km/h
@export var stall_speed_ms: float = 16.5      # ~59 km/h
@export var engine_thrust: float = 24.0
@export var drag_coeff: float = 0.012
@export var ground_friction: float = 4.5
@export var brake_decel: float = 18.0
@export var pitch_rate_rad: float = 1.25
@export var roll_rate_rad: float = 1.65
@export var yaw_rate_rad: float = 0.95
@export var ground_turn_rad: float = 1.45

@onready var visuals_root: Node3D = $Visuals
@onready var prop_pivot: Node3D = $PropellerPivot
@onready var camera_rig: Node3D = $CameraPivot
@onready var plane_camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D

var vehicle_display_name: String = "Airplane"
var is_occupied: bool = false
var _driver: CharacterBody3D = null
var _spawn_transform: Transform3D
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

var throttle: float = 0.0
var _forward_speed: float = 0.0
var _pitch_rad: float = 0.0
var _roll_rad: float = 0.0
var _yaw_rad: float = 0.0
var _is_airborne: bool = false
var _braking_now: bool = false
var _boundary_warning: bool = false
var _plane_audio: Node3D = null

var _scripted_active: bool = false
var _scripted_throttle_target: float = 0.0
var _scripted_pitch: float = 0.0
var _scripted_roll: float = 0.0
var _scripted_yaw: float = 0.0
var _scripted_brake: bool = false

func _ready() -> void:
	_spawn_transform = global_transform
	_yaw_rad = rotation.y
	floor_max_angle = deg_to_rad(45.0)
	plane_camera.current = false
	camera_rig.set_physics_process(false)
	camera_rig.set_process_unhandled_input(false)

	AirplaneMeshBuilder.populate_airplane(visuals_root, prop_pivot)
	_plane_audio = AirplaneAudioScript.new()
	_plane_audio.name = "AirplaneAudio"
	add_child(_plane_audio)

func _physics_process(delta: float) -> void:
	var throt_in: float = 0.0
	var roll_in: float = 0.0
	var pitch_in: float = 0.0
	var yaw_in: float = 0.0
	var brake_in: bool = false

	if is_occupied:
		if _driver:
			_driver.global_position = global_position + Vector3(0.0, 1.0, 0.0)
		if _scripted_active:
			throttle = move_toward(throttle, _scripted_throttle_target, 1.2 * delta)
			roll_in = _scripted_roll
			pitch_in = _scripted_pitch
			yaw_in = _scripted_yaw
			brake_in = _scripted_brake
		else:
			if Input.is_action_pressed("move_forward"):
				throt_in += 1.0
			if Input.is_action_pressed("move_back"):
				throt_in -= 1.0
			throttle = clampf(throttle + throt_in * 0.55 * delta, 0.0, 1.0)
			roll_in = Input.get_axis("move_right", "move_left") # A = +roll left, D = -roll right
			if Input.is_key_pressed(KEY_UP):
				pitch_in += 1.0
			if Input.is_key_pressed(KEY_DOWN):
				pitch_in -= 1.0
			if Input.is_key_pressed(KEY_LEFT):
				yaw_in += 1.0
			if Input.is_key_pressed(KEY_RIGHT):
				yaw_in -= 1.0
			brake_in = Input.is_action_pressed("jump")
	else:
		throttle = move_toward(throttle, 0.0, 0.8 * delta)

	_braking_now = brake_in
	var on_ground := is_on_floor()

	# Reverse-safe gentle ground taxi when S held at 0% throttle on ground
	var rev_taxi := false
	if is_occupied and not _scripted_active and on_ground and throttle <= 0.02 and Input.is_action_pressed("move_back") and _forward_speed <= 0.5:
		_forward_speed = move_toward(_forward_speed, -3.5, 4.0 * delta)
		rev_taxi = true

	# Engine thrust & drag
	if not rev_taxi:
		var accel := throttle * engine_thrust
		var drag := drag_coeff * _forward_speed * absf(_forward_speed)
		_forward_speed += (accel - drag) * delta

	if on_ground:
		if brake_in:
			_forward_speed = move_toward(_forward_speed, 0.0, brake_decel * delta)
		elif throttle < 0.05 and not rev_taxi:
			_forward_speed = move_toward(_forward_speed, 0.0, ground_friction * delta)

	_forward_speed = clampf(_forward_speed, -4.0, max_speed_ms)

	# Orientation: Ground steering vs Airborne flight controls
	if on_ground:
		_roll_rad = move_toward(_roll_rad, 0.0, 3.0 * delta)
		if absf(_forward_speed) > 0.4:
			var steer_in := roll_in if absf(roll_in) > 0.05 else yaw_in
			var dir_sign := 1.0 if _forward_speed >= 0.0 else -1.0
			_yaw_rad += steer_in * ground_turn_rad * dir_sign * delta
		# Allow nose-up rotation for takeoff above 75% of takeoff speed
		if _forward_speed >= takeoff_speed_ms * 0.75 and pitch_in > 0.0:
			_pitch_rad = move_toward(_pitch_rad, deg_to_rad(14.0), pitch_rate_rad * delta)
		else:
			_pitch_rad = move_toward(_pitch_rad, 0.0, 2.5 * delta)
	else:
		_pitch_rad = clampf(_pitch_rad + pitch_in * pitch_rate_rad * delta, deg_to_rad(-35.0), deg_to_rad(35.0))
		if absf(roll_in) > 0.05:
			_roll_rad = clampf(_roll_rad + roll_in * roll_rate_rad * delta, deg_to_rad(-48.0), deg_to_rad(48.0))
		else:
			_roll_rad = move_toward(_roll_rad, 0.0, 0.9 * delta)
		# Banking automatically contributes smooth turn yaw + manual rudder yaw
		_yaw_rad += (yaw_in * yaw_rate_rad + sin(_roll_rad) * 0.85) * delta
		# Stall protection
		if _forward_speed < stall_speed_ms:
			_pitch_rad = move_toward(_pitch_rad, deg_to_rad(-14.0), 1.4 * delta)

	rotation = Vector3(_pitch_rad, _yaw_rad, _roll_rad)

	# Forward velocity + Lift vs Gravity
	var fwd := -global_transform.basis.z
	var lift_ratio := clampf((_forward_speed - 14.0) / (takeoff_speed_ms - 14.0), 0.0, 1.35)
	if on_ground and _pitch_rad <= 0.02 and _forward_speed < takeoff_speed_ms:
		velocity.x = fwd.x * _forward_speed
		velocity.z = fwd.z * _forward_speed
		velocity.y = -1.5
	else:
		velocity.x = fwd.x * _forward_speed
		velocity.z = fwd.z * _forward_speed
		var target_vy := fwd.y * _forward_speed + (lift_ratio - 1.0) * 6.5
		if _forward_speed < stall_speed_ms:
			target_vy -= _gravity * 0.65
		velocity.y = lerpf(velocity.y, target_vy, 5.0 * delta)

	move_and_slide()
	_is_airborne = not is_on_floor() and global_position.y > 0.45

	# Soft airspace boundary warning (> 380m from Janak Chowk)
	var flat_dist := Vector2(global_position.x, global_position.z).length()
	_boundary_warning = flat_dist > 370.0
	if flat_dist > 430.0 and _is_airborne:
		var back_yaw := atan2(global_position.x, global_position.z)
		_yaw_rad = lerp_angle(_yaw_rad, back_yaw, 1.5 * delta)

	# Spin propeller proportional to throttle / speed
	var prop_rpm := (throttle * 34.0 + (_forward_speed / max_speed_ms) * 14.0) if (is_occupied or throttle > 0.05) else 0.0
	prop_pivot.rotate_z(prop_rpm * delta)

	if _plane_audio:
		_plane_audio.update_audio(throttle, get_speed_kmh(), _is_airborne, _braking_now, is_occupied)

func _unhandled_input(event: InputEvent) -> void:
	if is_occupied and event.is_action_pressed("reset_vehicle"):
		if is_on_floor() or global_position.y < 2.0:
			reset_vehicle_position()

func enter_vehicle(driver: CharacterBody3D) -> void:
	if is_occupied:
		return
	_driver = driver
	is_occupied = true
	driver.set_vehicle_occupied(true)
	camera_rig.rotation.y = 0.0
	camera_rig._target_yaw = 0.0
	camera_rig.set_physics_process(true)
	camera_rig.set_process_unhandled_input(true)
	plane_camera.current = true

func exit_vehicle() -> bool:
	if not is_occupied or _driver == null:
		return false
	# Never allow unsafe mid-air or high-speed exit
	if not is_on_floor() or get_speed_kmh() > 10.0:
		return false
	var exit_pos := _find_safe_exit_position()
	var driver := _driver
	_driver = null
	is_occupied = false
	_scripted_active = false
	throttle = 0.0
	_forward_speed = 0.0
	camera_rig.set_physics_process(false)
	camera_rig.set_process_unhandled_input(false)
	plane_camera.current = false
	driver.global_position = exit_pos
	driver.set_vehicle_occupied(false)
	if _plane_audio:
		_plane_audio.play_shutdown()
	return true

func _find_safe_exit_position() -> Vector3:
	var space := get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 1.75
	query.shape = cap
	query.collision_mask = 1
	for off: Vector3 in [Vector3(-2.4, 1.0, -0.5), Vector3(2.4, 1.0, -0.5), Vector3(0.0, 2.5, 0.0)]:
		var pt: Vector3 = global_transform * off
		query.transform = Transform3D(Basis.IDENTITY, pt)
		if space.intersect_shape(query, 1).is_empty():
			return pt
	return global_position + Vector3(0.0, 2.5, 0.0)

func reset_vehicle_position() -> void:
	throttle = 0.0
	_forward_speed = 0.0
	_pitch_rad = 0.0
	_roll_rad = 0.0
	velocity = Vector3.ZERO
	global_transform = _spawn_transform
	_yaw_rad = rotation.y

func get_speed_kmh() -> float:
	return absf(_forward_speed) * 3.6

func get_altitude_m() -> float:
	return maxf(0.0, global_position.y)

func get_vertical_speed_ms() -> float:
	return velocity.y

func get_heading_deg() -> int:
	var deg := int(round(rad_to_deg(-_yaw_rad))) % 360
	if deg < 0:
		deg += 360
	return deg

func get_gear_label() -> String:
	return "AIR" if _is_airborne else ("REV" if _forward_speed < -0.3 else "GND")

func get_vehicle_state_label() -> String:
	if not is_occupied:
		return "PARKED"
	if _is_airborne:
		if velocity.y > 1.5:
			return "CLIMBING"
		elif velocity.y < -1.5:
			return "DESCENDING"
		return "FLYING"
	if _braking_now:
		return "BRAKING"
	if _forward_speed > 2.0:
		return "TAXIING"
	return "IDLE"

func set_scripted_flight(active: bool, target_throt: float = 0.0, pitch: float = 0.0, roll: float = 0.0, yaw: float = 0.0, brake: bool = false) -> void:
	_scripted_active = active
	_scripted_throttle_target = target_throt
	_scripted_pitch = pitch
	_scripted_roll = roll
	_scripted_yaw = yaw
	_scripted_brake = brake
