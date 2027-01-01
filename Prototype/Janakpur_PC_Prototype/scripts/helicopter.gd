extends CharacterBody3D
## Arcade-Style Civilian Helicopter Controller (Phase 24).
## Controls: W/S forward/backward, A/D strafe left/right,
## Arrow Up/Down climb/descend, Arrow Left/Right yaw, Space brake/hover stabilize, E enter/exit, R reset.

const HeliMeshBuilder := preload("res://scripts/helicopter_mesh_builder.gd")
const HeliAudioScript := preload("res://scripts/audio/helicopter_audio.gd")

@export_group("Helicopter Physics")
@export var max_horiz_speed: float = 34.0   # ~122 km/h
@export var max_vert_speed: float = 12.0
@export var horiz_accel: float = 18.0
@export var vert_accel: float = 14.0
@export var yaw_rate_rad: float = 1.65
@export var hover_damping: float = 4.2

@onready var visuals_root: Node3D = $Visuals
@onready var main_rotor: Node3D = $MainRotorPivot
@onready var tail_rotor: Node3D = $TailRotorPivot
@onready var camera_rig: Node3D = $CameraPivot
@onready var heli_camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D

var vehicle_display_name: String = "Helicopter"
var is_occupied: bool = false
var _driver: CharacterBody3D = null
var _spawn_transform: Transform3D
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")

var rotor_rpm_norm: float = 0.0
var _yaw_rad: float = 0.0
var _pitch_vis: float = 0.0
var _roll_vis: float = 0.0
var _is_airborne: bool = false
var _is_hovering: bool = false
var _is_braking: bool = false
var _heli_audio: Node3D = null

var _scripted_active: bool = false
var _scr_fwd: float = 0.0
var _scr_strafe: float = 0.0
var _scr_vert: float = 0.0
var _scr_yaw: float = 0.0
var _scr_brake: bool = false

func _ready() -> void:
	_spawn_transform = global_transform
	_yaw_rad = rotation.y
	floor_max_angle = deg_to_rad(45.0)
	heli_camera.current = false
	camera_rig.set_physics_process(false)
	camera_rig.set_process_unhandled_input(false)

	HeliMeshBuilder.populate_helicopter(visuals_root, main_rotor, tail_rotor)
	_heli_audio = HeliAudioScript.new()
	_heli_audio.name = "HelicopterAudio"
	add_child(_heli_audio)

func _physics_process(delta: float) -> void:
	var fwd_in: float = 0.0
	var strafe_in: float = 0.0
	var vert_in: float = 0.0
	var yaw_in: float = 0.0
	var brake_in: bool = false

	if is_occupied:
		rotor_rpm_norm = move_toward(rotor_rpm_norm, 1.0, 0.75 * delta)
		if _driver:
			_driver.global_position = global_position + Vector3(0.0, 1.0, 0.0)
		if _scripted_active:
			fwd_in = _scr_fwd
			strafe_in = _scr_strafe
			vert_in = _scr_vert
			yaw_in = _scr_yaw
			brake_in = _scr_brake
		else:
			fwd_in = Input.get_axis("move_back", "move_forward")
			strafe_in = Input.get_axis("move_left", "move_right")
			if Input.is_key_pressed(KEY_UP):
				vert_in += 1.0
			if Input.is_key_pressed(KEY_DOWN):
				vert_in -= 1.0
			if Input.is_key_pressed(KEY_LEFT):
				yaw_in += 1.0
			if Input.is_key_pressed(KEY_RIGHT):
				yaw_in -= 1.0
			brake_in = Input.is_action_pressed("jump")
	else:
		rotor_rpm_norm = move_toward(rotor_rpm_norm, 0.0, 0.45 * delta)

	_is_braking = brake_in
	var on_ground := is_on_floor()

	if rotor_rpm_norm >= 0.55 and is_occupied:
		_yaw_rad += yaw_in * yaw_rate_rad * delta
		var yaw_basis := Basis(Vector3.UP, _yaw_rad)
		var fwd_dir := -yaw_basis.z
		var right_dir := yaw_basis.x

		if brake_in:
			velocity.x = move_toward(velocity.x, 0.0, horiz_accel * 1.6 * delta)
			velocity.z = move_toward(velocity.z, 0.0, horiz_accel * 1.6 * delta)
			velocity.y = move_toward(velocity.y, 0.0 if not on_ground else -1.0, vert_accel * 1.5 * delta)
		else:
			var desired_h := (fwd_dir * fwd_in + right_dir * strafe_in)
			if desired_h.length_squared() > 1.0:
				desired_h = desired_h.normalized()
			desired_h *= max_horiz_speed
			if absf(fwd_in) > 0.05 or absf(strafe_in) > 0.05:
				velocity.x = move_toward(velocity.x, desired_h.x, horiz_accel * delta)
				velocity.z = move_toward(velocity.z, desired_h.z, horiz_accel * delta)
			else:
				velocity.x = move_toward(velocity.x, 0.0, hover_damping * 2.5 * delta)
				velocity.z = move_toward(velocity.z, 0.0, hover_damping * 2.5 * delta)

			if absf(vert_in) > 0.05:
				velocity.y = move_toward(velocity.y, vert_in * max_vert_speed, vert_accel * delta)
			elif not on_ground:
				# Hover stabilization holds altitude cleanly
				velocity.y = move_toward(velocity.y, 0.0, hover_damping * 3.0 * delta)
			else:
				velocity.y = -1.0
	else:
		if not on_ground:
			velocity.y -= _gravity * 0.65 * delta
		else:
			velocity.y = 0.0
		velocity.x = move_toward(velocity.x, 0.0, 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 5.0 * delta)

	# Visual pitch/roll tilt during flight
	var target_pitch := -fwd_in * deg_to_rad(14.0) if (is_occupied and not on_ground and not brake_in) else 0.0
	var target_roll := -strafe_in * deg_to_rad(16.0) if (is_occupied and not on_ground and not brake_in) else 0.0
	_pitch_vis = lerpf(_pitch_vis, target_pitch, 5.0 * delta)
	_roll_vis = lerpf(_roll_vis, target_roll, 5.0 * delta)
	rotation = Vector3(_pitch_vis, _yaw_rad, _roll_vis)

	# Soft airspace boundary keep-in (> 390m)
	var flat_dist := Vector2(global_position.x, global_position.z).length()
	if flat_dist > 395.0:
		var push_in := Vector3(-global_position.x, 0.0, -global_position.z).normalized() * 12.0
		velocity.x = lerpf(velocity.x, push_in.x, 3.0 * delta)
		velocity.z = lerpf(velocity.z, push_in.z, 3.0 * delta)

	move_and_slide()
	_is_airborne = not is_on_floor() and global_position.y > 0.35
	_is_hovering = (_is_airborne and Vector2(velocity.x, velocity.z).length() < 2.5 and absf(velocity.y) < 1.2)

	# Rotor animation (lightweight visual rotation)
	if rotor_rpm_norm > 0.005:
		main_rotor.rotate_y(rotor_rpm_norm * 28.0 * delta)
		tail_rotor.rotate_x(rotor_rpm_norm * 38.0 * delta)

	if _heli_audio:
		_heli_audio.update_audio(rotor_rpm_norm, get_speed_kmh(), _is_airborne, is_occupied)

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
	heli_camera.current = true

func exit_vehicle() -> bool:
	if not is_occupied or _driver == null:
		return false
	if not is_on_floor() or get_speed_kmh() > 6.0:
		return false
	var exit_pos := _find_safe_exit_position()
	var driver := _driver
	_driver = null
	is_occupied = false
	_scripted_active = false
	velocity = Vector3.ZERO
	camera_rig.set_physics_process(false)
	camera_rig.set_process_unhandled_input(false)
	heli_camera.current = false
	driver.global_position = exit_pos
	driver.set_vehicle_occupied(false)
	if _heli_audio:
		_heli_audio.play_shutdown()
	return true

func _find_safe_exit_position() -> Vector3:
	var space := get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 1.75
	query.shape = cap
	query.collision_mask = 1
	for off: Vector3 in [Vector3(-2.2, 1.0, 0.0), Vector3(2.2, 1.0, 0.0), Vector3(0.0, 2.4, 0.0)]:
		var pt: Vector3 = global_transform * off
		query.transform = Transform3D(Basis.IDENTITY, pt)
		if space.intersect_shape(query, 1).is_empty():
			return pt
	return global_position + Vector3(0.0, 2.4, 0.0)

func reset_vehicle_position() -> void:
	velocity = Vector3.ZERO
	_pitch_vis = 0.0
	_roll_vis = 0.0
	global_transform = _spawn_transform
	_yaw_rad = rotation.y

func get_speed_kmh() -> float:
	return Vector2(velocity.x, velocity.z).length() * 3.6

func get_altitude_m() -> float:
	return maxf(0.0, global_position.y)

func get_vertical_speed_ms() -> float:
	return velocity.y

func get_heading_deg() -> int:
	var deg := int(round(rad_to_deg(-_yaw_rad))) % 360
	if deg < 0:
		deg += 360
	return deg

func get_vehicle_state_label() -> String:
	if not is_occupied:
		return "PARKED"
	if _is_hovering:
		return "HOVERING"
	if _is_airborne:
		if velocity.y > 1.2:
			return "CLIMBING"
		elif velocity.y < -1.2:
			return "DESCENDING"
		return "FLYING"
	if _is_braking:
		return "BRAKING"
	return "IDLE"

func set_scripted_heli(active: bool, fwd: float = 0.0, strafe: float = 0.0, vert: float = 0.0, yaw: float = 0.0, brake: bool = false) -> void:
	_scripted_active = active
	_scr_fwd = fwd
	_scr_strafe = strafe
	_scr_vert = vert
	_scr_yaw = yaw
	_scr_brake = brake
