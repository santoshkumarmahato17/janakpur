extends CharacterBody3D

const VehicleMeshBuilder := preload("res://scripts/vehicle_mesh_builder.gd")
const VehicleAudioScript := preload("res://scripts/audio/vehicle_audio.gd")
## Modular 4-wheeled prototype vehicle using a deterministic CharacterBody3D
## arcade-simulation controller (chosen over Godot's VehicleBody3D after
## Phase 7 testing showed insufficient traction/responsiveness in GodotPhysics3D).

@export_group("Driving Physics")
@export var max_speed_kmh: float = 75.0
@export var max_reverse_kmh: float = 35.0
@export var acceleration: float = 12.0
@export var reverse_acceleration: float = 9.0
@export var brake_deceleration: float = 24.0
@export var handbrake_deceleration: float = 34.0
@export var coast_friction: float = 5.5
@export var max_steer_deg: float = 32.0
@export var turn_rate_rad: float = 2.2

@onready var visuals_root: Node3D = $Visuals
@onready var camera_rig: Node3D = $CameraPivot
@onready var vehicle_camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var interaction_area: Area3D = $InteractionArea
@onready var wheel_fl: Node3D = $Wheel_FL
@onready var wheel_fr: Node3D = $Wheel_FR
@onready var wheel_rl: Node3D = $Wheel_RL
@onready var wheel_rr: Node3D = $Wheel_RR

var _paint_mat: StandardMaterial3D
var _tail_mat: StandardMaterial3D
var _rev_mat: StandardMaterial3D
var _steering_wheel: Node3D = null
var _speed_needle: Node3D = null
var _ind_l_mat: StandardMaterial3D = null
var _ind_r_mat: StandardMaterial3D = null
var _first_person_cam: Camera3D = null
var _headlight_spot: SpotLight3D = null
var _dn_mgr: Node3D = null
var _is_first_person: bool = false
var _hazard_on: bool = false
var _ind_blink_timer: float = 0.0
var _v_key_held: bool = false
var _j_key_held: bool = false
var _wanted_mgr: Node3D = null
var _incident_cd: float = 0.0
var _veh_audio: Node3D = null

var vehicle_display_name: String = "Car"
var is_occupied: bool = false
var _driver: CharacterBody3D = null
var _spawn_transform: Transform3D
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _forward_speed: float = 0.0
var _steer_angle: float = 0.0
var _braking_now: bool = false
var _handbrake_now: bool = false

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
	_paint_mat = VehicleMeshBuilder.make_paint_material(Color(0.86, 0.88, 0.91))
	_wanted_mgr = get_node_or_null("../WantedManager")
	_dn_mgr = get_node_or_null("../DayNightManager")
	_tail_mat = VehicleMeshBuilder.make_taillight_material()
	_rev_mat = VehicleMeshBuilder.make_reverselight_material()
	var parts: Dictionary = VehicleMeshBuilder.populate_detailed_vehicle(
		visuals_root,
		[wheel_fl, wheel_fr, wheel_rl, wheel_rr],
		"SEDAN",
		_paint_mat,
		_tail_mat,
		_rev_mat
	)
	_steering_wheel = parts.get("steering_wheel")
	_speed_needle = parts.get("speed_needle")
	_ind_l_mat = parts.get("ind_l_mat")
	_ind_r_mat = parts.get("ind_r_mat")

	_first_person_cam = Camera3D.new()
	_first_person_cam.name = "FirstPersonCam"
	_first_person_cam.position = Vector3(-0.34, 1.18, -0.14)
	_first_person_cam.rotation_degrees = Vector3(-10.5, 0.0, 0.0)
	_first_person_cam.fov = 74.0
	_first_person_cam.far = 450.0
	_first_person_cam.current = false
	add_child(_first_person_cam)

	_headlight_spot = SpotLight3D.new()
	_headlight_spot.name = "CarHeadlight"
	_headlight_spot.position = Vector3(0.0, 0.62, -2.28)
	_headlight_spot.spot_range = 36.0
	_headlight_spot.spot_angle = 36.0
	_headlight_spot.light_energy = 2.4
	_headlight_spot.light_color = Color(1.0, 0.95, 0.84)
	_headlight_spot.shadow_enabled = false
	_headlight_spot.visible = false
	add_child(_headlight_spot)
	_veh_audio = VehicleAudioScript.new()
	_veh_audio.name = "VehicleAudio"
	add_child(_veh_audio)
	_veh_audio.setup("sedan_engine", "horn_car", false)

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
			_driver.global_position = global_position + Vector3(0.0, 0.6, 0.0)
		if Input.is_key_pressed(KEY_V) and not _v_key_held:
			_v_key_held = true
			toggle_first_person()
		elif not Input.is_key_pressed(KEY_V):
			_v_key_held = false
		if Input.is_key_pressed(KEY_J) and not _j_key_held:
			_j_key_held = true
			_hazard_on = not _hazard_on
		elif not Input.is_key_pressed(KEY_J):
			_j_key_held = false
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
		if _forward_speed < -0.5:
			_forward_speed = move_toward(_forward_speed, 0.0, brake_deceleration * delta)
			_braking_now = true
		else:
			_forward_speed = move_toward(_forward_speed, max_fwd * throttle_input, acceleration * delta)
	elif throttle_input < -0.05:
		if _forward_speed > 0.5:
			_forward_speed = move_toward(_forward_speed, 0.0, brake_deceleration * delta)
			_braking_now = true
		else:
			_forward_speed = move_toward(_forward_speed, max_rev * throttle_input, reverse_acceleration * delta)
			_braking_now = true
	else:
		_forward_speed = move_toward(_forward_speed, 0.0, coast_friction * delta)

	# Steering (only turns when moving, reverses turn direction when reversing)
	_steer_angle = move_toward(_steer_angle, steer_input * deg_to_rad(max_steer_deg), 6.0 * delta)
	if absf(_forward_speed) > 0.35:
		var speed_factor := clampf(absf(_forward_speed) / 8.0, 0.25, 1.0)
		var dir_sign := 1.0 if _forward_speed >= 0.0 else -1.0
		rotate_y(steer_input * turn_rate_rad * speed_factor * dir_sign * delta)

	var forward_dir := -global_transform.basis.z
	velocity.x = forward_dir.x * _forward_speed
	velocity.z = forward_dir.z * _forward_speed

	move_and_slide()

	# Damp speed on head-on collision & report vehicle-hit incidents
	if _incident_cd > 0.0:
		_incident_cd -= delta
	if get_slide_collision_count() > 0:
		for i in get_slide_collision_count():
			var col := get_slide_collision(i)
			if col and absf(col.get_normal().y) < 0.5:
				var collider := col.get_collider()
				if is_occupied and _incident_cd <= 0.0 and absf(_forward_speed) > 4.0 and collider is CollisionObject3D and ((collider as CollisionObject3D).collision_layer & 4) != 0:
					if _wanted_mgr:
						_wanted_mgr.report_incident(global_position, 1)
						_incident_cd = 3.0
				_forward_speed *= 0.25
				break

	_update_wheel_visuals(delta)
	_set_taillight_bright(_braking_now, _forward_speed < -0.3)
	if _steering_wheel:
		_steering_wheel.rotation.z = _steer_angle * 2.2
	if _speed_needle:
		_speed_needle.rotation.z = lerpf(0.9, -0.9, clampf(get_speed_kmh() / max_speed_kmh, 0.0, 1.0))
	_ind_blink_timer += delta
	var blink_on := fmod(_ind_blink_timer, 0.7) < 0.35
	if _ind_l_mat:
		_ind_l_mat.emission_enabled = blink_on and (_hazard_on or _steer_angle > 0.08)
	if _ind_r_mat:
		_ind_r_mat.emission_enabled = blink_on and (_hazard_on or _steer_angle < -0.08)
	if _headlight_spot and _dn_mgr and _dn_mgr.has_method("are_streetlights_on"):
		_headlight_spot.visible = is_occupied and _dn_mgr.are_streetlights_on()
	if _veh_audio:
		_veh_audio.update_state(get_speed_kmh(), _braking_now, is_occupied, delta)

func _update_wheel_visuals(delta: float) -> void:
	wheel_fl.rotation.y = _steer_angle
	wheel_fr.rotation.y = _steer_angle
	var spin := (_forward_speed / 0.36) * delta
	for w: Node3D in [wheel_fl, wheel_fr, wheel_rl, wheel_rr]:
		var mesh_child := w.get_child(0) as Node3D
		if mesh_child:
			mesh_child.rotate_x(-spin)

func _unhandled_input(event: InputEvent) -> void:
	if is_occupied and event.is_action_pressed("reset_vehicle"):
		reset_vehicle_position()
	elif is_occupied and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_H:
		if _veh_audio:
			_veh_audio.play_horn()

func reset_vehicle_position() -> void:
	_forward_speed = 0.0
	velocity = Vector3.ZERO
	var flat_yaw := global_rotation.y
	global_position = Vector3(global_position.x, maxf(global_position.y + 0.5, 0.5), global_position.z)
	global_rotation = Vector3(0.0, flat_yaw, 0.0)

func reset_to_spawn() -> void:
	_forward_speed = 0.0
	velocity = Vector3.ZERO
	global_transform = _spawn_transform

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
	_is_first_person = false
	_first_person_cam.current = false
	vehicle_camera.current = true

func toggle_first_person() -> void:
	if not is_occupied:
		return
	_is_first_person = not _is_first_person
	if _is_first_person:
		vehicle_camera.current = false
		_first_person_cam.current = true
	else:
		_first_person_cam.current = false
		vehicle_camera.current = true

func get_rpm() -> int:
	var norm: float = clampf(get_speed_kmh() / max_speed_kmh, 0.0, 1.0)
	return int(850.0 + norm * 5400.0)

func exit_vehicle() -> bool:
	if not is_occupied or _driver == null:
		return false
	var exit_pos := _find_safe_exit_position()
	var driver := _driver
	_driver = null
	is_occupied = false
	_scripted_active = false
	_is_first_person = false
	_first_person_cam.current = false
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
		Vector3(-2.3, 1.0, 0.0),
		Vector3(2.3, 1.0, 0.0),
		Vector3(0.0, 1.0, 3.2),
		Vector3(0.0, 1.0, -3.2),
		Vector3(0.0, 2.4, 0.0)
	]
	for off: Vector3 in local_offsets:
		var world_pt: Vector3 = global_transform * off
		query.transform = Transform3D(Basis.IDENTITY, world_pt)
		var hits := space.intersect_shape(query, 1)
		if hits.is_empty():
			return world_pt
	return global_position + Vector3(0.0, 2.5, 0.0)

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

func _set_taillight_bright(brake_active: bool, reverse_active: bool = false) -> void:
	if _tail_mat:
		_tail_mat.emission_energy_multiplier = 1.6 if brake_active else 0.35
	if _rev_mat:
		_rev_mat.emission_enabled = reverse_active

func set_scripted_drive(active: bool, throttle: float = 0.0, steer: float = 0.0, handbrake_on: bool = false) -> void:
	_scripted_active = active
	_scripted_throttle = throttle
	_scripted_steer = steer
	_scripted_handbrake = handbrake_on
