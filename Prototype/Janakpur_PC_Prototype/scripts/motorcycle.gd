extends CharacterBody3D
## Modular 2-wheeled arcade-style motorcycle controller for Janakpur Open World.
## Features smooth acceleration, braking, reverse, steering, visual lean when turning,
## nighttime headlight response, safe-exit obstacle check, and third-person camera.

const VehicleMeshBuilder := preload("res://scripts/vehicle_mesh_builder.gd")
const VehicleAudioScript := preload("res://scripts/audio/vehicle_audio.gd")

@export_group("Motorcycle Physics")
@export var max_speed_kmh: float = 85.0
@export var max_reverse_kmh: float = 16.0
@export var acceleration: float = 15.0
@export var reverse_acceleration: float = 6.0
@export var brake_deceleration: float = 28.0
@export var handbrake_deceleration: float = 36.0
@export var coast_friction: float = 5.0
@export var max_steer_deg: float = 30.0
@export var turn_rate_rad: float = 2.8
@export var max_lean_deg: float = 22.0

@onready var visuals_root: Node3D = $Visuals
@onready var camera_rig: Node3D = $CameraPivot
@onready var vehicle_camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var wheel_f: Node3D = $Wheel_F
@onready var wheel_r: Node3D = $Wheel_R

var vehicle_display_name: String = "Motorcycle"
var is_occupied: bool = false
var _driver: CharacterBody3D = null
var _spawn_transform: Transform3D
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _forward_speed: float = 0.0
var _steer_angle: float = 0.0
var _lean_angle: float = 0.0
var _braking_now: bool = false
var _handbrake_now: bool = false

var _paint_mat: StandardMaterial3D
var _head_mat: StandardMaterial3D
var _tail_mat: StandardMaterial3D
var _rev_mat: StandardMaterial3D
var _dn_mgr: Node3D = null
var _veh_audio: Node3D = null

var _scripted_active: bool = false
var _scripted_throttle: float = 0.0
var _scripted_steer: float = 0.0
var _scripted_handbrake: bool = false

func _ready() -> void:
	_spawn_transform = global_transform
	floor_max_angle = deg_to_rad(45.0)
	vehicle_camera.current = false
	camera_rig.set_physics_process(false)
	camera_rig.set_process_unhandled_input(false)

	_dn_mgr = get_node_or_null("../DayNightManager")
	_paint_mat = VehicleMeshBuilder.make_paint_material(Color(0.76, 0.14, 0.16))
	_head_mat = StandardMaterial3D.new()
	_head_mat.albedo_color = Color(1.0, 0.97, 0.85)
	_head_mat.emission_enabled = true
	_head_mat.emission = Color(1.0, 0.95, 0.75)
	_head_mat.emission_energy_multiplier = 0.8
	_tail_mat = VehicleMeshBuilder.make_taillight_material()
	_rev_mat = VehicleMeshBuilder.make_reverselight_material()

	VehicleMeshBuilder.populate_motorcycle(
		visuals_root, wheel_f, wheel_r,
		_paint_mat, _head_mat, _tail_mat, _rev_mat
	)
	_veh_audio = VehicleAudioScript.new()
	_veh_audio.name = "VehicleAudio"
	add_child(_veh_audio)
	_veh_audio.setup("moto_engine", "horn_moto", false)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0

	var throttle_input: float = 0.0
	var steer_input: float = 0.0
	var handbrake_pressed: bool = false

	if is_occupied:
		if _driver:
			_driver.global_position = global_position + Vector3(0.0, 0.7, 0.0)
		if _scripted_active:
			throttle_input = _scripted_throttle
			steer_input = _scripted_steer
			handbrake_pressed = _scripted_handbrake
		else:
			if Input.is_action_pressed("move_forward"):
				throttle_input += 1.0
			if Input.is_action_pressed("move_back"):
				throttle_input -= 1.0
			if Input.is_action_pressed("move_left"):
				steer_input += 1.0
			if Input.is_action_pressed("move_right"):
				steer_input -= 1.0
			handbrake_pressed = Input.is_action_pressed("jump")

	var max_fwd := max_speed_kmh / 3.6
	var max_rev := max_reverse_kmh / 3.6
	_handbrake_now = handbrake_pressed
	_braking_now = false

	if handbrake_pressed:
		_forward_speed = move_toward(_forward_speed, 0.0, handbrake_deceleration * delta)
		_braking_now = true
	elif throttle_input > 0.05:
		if _forward_speed < -0.4:
			_forward_speed = move_toward(_forward_speed, 0.0, brake_deceleration * delta)
			_braking_now = true
		else:
			_forward_speed = move_toward(_forward_speed, max_fwd * throttle_input, acceleration * delta)
	elif throttle_input < -0.05:
		if _forward_speed > 0.4:
			_forward_speed = move_toward(_forward_speed, 0.0, brake_deceleration * delta)
			_braking_now = true
		else:
			_forward_speed = move_toward(_forward_speed, max_rev * throttle_input, reverse_acceleration * delta)
			_braking_now = true
	else:
		_forward_speed = move_toward(_forward_speed, 0.0, coast_friction * delta)

	_steer_angle = move_toward(_steer_angle, steer_input * deg_to_rad(max_steer_deg), 7.0 * delta)
	var speed_factor := clampf(absf(_forward_speed) / 7.0, 0.30, 1.0)
	if absf(_forward_speed) > 0.25:
		var dir_sign := 1.0 if _forward_speed >= 0.0 else -1.0
		rotate_y(steer_input * turn_rate_rad * speed_factor * dir_sign * delta)

	# Visual lean when turning (never falls over uncontrollably)
	var target_lean := steer_input * deg_to_rad(max_lean_deg) * clampf(_forward_speed / 12.0, 0.0, 1.0)
	_lean_angle = lerpf(_lean_angle, target_lean, clampf(8.0 * delta, 0.0, 1.0))
	visuals_root.rotation.z = _lean_angle

	var forward_dir := -global_transform.basis.z
	velocity.x = forward_dir.x * _forward_speed
	velocity.z = forward_dir.z * _forward_speed
	move_and_slide()

	if get_slide_collision_count() > 0:
		for i in get_slide_collision_count():
			var col := get_slide_collision(i)
			if col and absf(col.get_normal().y) < 0.5:
				_forward_speed *= 0.25
				break

	_update_visuals(delta)
	if _veh_audio:
		_veh_audio.update_state(get_speed_kmh(), _braking_now, is_occupied, delta)

func _update_visuals(delta: float) -> void:
	wheel_f.rotation.y = _steer_angle
	var spin := (_forward_speed / 0.31) * delta
	for w: Node3D in [wheel_f, wheel_r]:
		if w.get_child_count() > 0:
			(w.get_child(0) as Node3D).rotate_x(-spin)

	if _tail_mat:
		_tail_mat.emission_energy_multiplier = 1.6 if _braking_now else 0.35
	if _head_mat:
		var is_night: bool = (_dn_mgr != null and _dn_mgr.are_streetlights_on())
		_head_mat.emission_energy_multiplier = 2.2 if is_night else 0.8

func _unhandled_input(event: InputEvent) -> void:
	if is_occupied and event.is_action_pressed("reset_vehicle"):
		reset_vehicle_position()
	elif is_occupied and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_H:
		if _veh_audio:
			_veh_audio.play_horn()

func reset_vehicle_position() -> void:
	_forward_speed = 0.0
	_lean_angle = 0.0
	visuals_root.rotation.z = 0.0
	velocity = Vector3.ZERO
	var flat_yaw := global_rotation.y
	global_position = Vector3(global_position.x, maxf(global_position.y + 0.5, 0.5), global_position.z)
	global_rotation = Vector3(0.0, flat_yaw, 0.0)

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
	vehicle_camera.current = true

func exit_vehicle() -> bool:
	if not is_occupied or _driver == null:
		return false
	var exit_pos := _find_safe_exit_position()
	var driver := _driver
	_driver = null
	is_occupied = false
	_scripted_active = false
	_lean_angle = 0.0
	visuals_root.rotation.z = 0.0
	camera_rig.set_physics_process(false)
	camera_rig.set_process_unhandled_input(false)
	vehicle_camera.current = false
	driver.global_position = exit_pos
	driver.set_vehicle_occupied(false)
	if _veh_audio:
		_veh_audio.play_engine_shutdown()
	return true

func _find_safe_exit_position() -> Vector3:
	var space := get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.42
	cap.height = 1.75
	query.shape = cap
	query.collision_mask = 1

	var local_offsets := [
		Vector3(-1.5, 1.0, 0.0),
		Vector3(1.5, 1.0, 0.0),
		Vector3(0.0, 1.0, 2.2),
		Vector3(0.0, 1.0, -2.2),
		Vector3(0.0, 2.0, 0.0)
	]
	for off: Vector3 in local_offsets:
		var world_pt: Vector3 = global_transform * off
		query.transform = Transform3D(Basis.IDENTITY, world_pt)
		if space.intersect_shape(query, 1).is_empty():
			return world_pt
	return global_position + Vector3(0.0, 2.0, 0.0)

func get_speed_kmh() -> float:
	return absf(_forward_speed) * 3.6

func get_gear_label() -> String:
	if absf(_forward_speed) < 0.3:
		return "N"
	return "DRIVE" if _forward_speed > 0.0 else "REVERSE"

func get_vehicle_state_label() -> String:
	if not is_occupied:
		return "PARKED"
	if _handbrake_now:
		return "HANDBRAKE"
	if _braking_now:
		return "BRAKING"
	if absf(_forward_speed) > 0.3:
		return "DRIVING"
	return "IDLE"

func get_lean_deg() -> float:
	return rad_to_deg(_lean_angle)

func set_scripted_drive(active: bool, throttle: float = 0.0, steer: float = 0.0, handbrake_on: bool = false) -> void:
	_scripted_active = active
	_scripted_throttle = throttle
	_scripted_steer = steer
	_scripted_handbrake = handbrake_on
