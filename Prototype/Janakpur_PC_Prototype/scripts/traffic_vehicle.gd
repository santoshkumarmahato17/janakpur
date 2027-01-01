extends CharacterBody3D

const VehicleMeshBuilder := preload("res://scripts/vehicle_mesh_builder.gd")
const JMats := preload("res://scripts/janakpur_materials.gd")
const VehicleAudioScript := preload("res://scripts/audio/vehicle_audio.gd")
## Deterministic AI traffic vehicle with state machine:
## IDLE, ACCELERATING, CRUISING, BRAKING, STOPPED, TURNING, WAITING.
## Supports Sedan, Hatchback, Delivery, Motorcycle, and E-Rickshaw types.

enum VehicleType { SEDAN, HATCHBACK, DELIVERY, MOTORCYCLE, ERICKSHAW, CITY_BUS, MINIBUS }
enum AIState { IDLE, ACCELERATING, CRUISING, BRAKING, STOPPED, TURNING, WAITING }

@export var cruise_speed: float = 10.5
@export var acceleration_rate: float = 6.5
@export var brake_rate: float = 14.0
@export var turn_speed_rad: float = 3.2
@export var waypoint_reach_dist: float = 2.6

@onready var visuals_root: Node3D = $Visuals
@onready var wheel_fl: Node3D = $Wheel_FL
@onready var wheel_fr: Node3D = $Wheel_FR
@onready var wheel_rl: Node3D = $Wheel_RL
@onready var wheel_rr: Node3D = $Wheel_RR
@onready var forward_ray: RayCast3D = $ForwardRay

var _paint_mat: StandardMaterial3D
var _tail_mat: StandardMaterial3D
var _rev_mat: StandardMaterial3D

var vehicle_id: String = "Traffic_01"
var vehicle_type: VehicleType = VehicleType.SEDAN
var current_state: AIState = AIState.IDLE

var _route_points: PackedVector3Array = PackedVector3Array()
var _route_index: int = 0
var _current_speed: float = 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _signals: Array[Node3D] = []
var _stuck_timer: float = 0.0
var _last_pos: Vector3 = Vector3.ZERO
var _wait_timer: float = 0.0
var _distance_to_player: float = 0.0
var _signal_check_timer: float = 0.0
var _cached_signal_stop: bool = false
var _veh_audio: Node3D = null
var _bus_stop_wait: float = 0.0
var _bus_stop_cooldown: float = 0.0
var _bus_stop_positions: Array[Vector3] = []

func _ready() -> void:
	_last_pos = global_position
	forward_ray.enabled = true

func configure_vehicle(id_str: String, v_type: VehicleType, body_mat: Material, _cabin_mat: Material) -> void:
	vehicle_id = id_str
	vehicle_type = v_type
	_paint_mat = body_mat as StandardMaterial3D
	_tail_mat = VehicleMeshBuilder.make_taillight_material()
	_rev_mat = VehicleMeshBuilder.make_reverselight_material()
	JMats.ensure_initialized()

	if v_type == VehicleType.MOTORCYCLE:
		cruise_speed = 12.0
		wheel_fr.visible = false
		wheel_rr.visible = false
		VehicleMeshBuilder.populate_motorcycle(
			visuals_root, wheel_fl, wheel_rl,
			_paint_mat, VehicleMeshBuilder.mat_headlight, _tail_mat, _rev_mat
		)
	elif v_type == VehicleType.ERICKSHAW:
		cruise_speed = 7.8
		wheel_fr.visible = false
		var canopy_mat := VehicleMeshBuilder.make_paint_material(Color(0.92, 0.78, 0.20))
		VehicleMeshBuilder.populate_erickshaw(
			visuals_root, wheel_fl, wheel_rl, wheel_rr,
			_paint_mat, canopy_mat, JMats.mat_mithila_band,
			VehicleMeshBuilder.mat_headlight, _tail_mat, _rev_mat
		)
	elif v_type == VehicleType.CITY_BUS or v_type == VehicleType.MINIBUS:
		var is_bus := (v_type == VehicleType.CITY_BUS)
		cruise_speed = 9.2 if is_bus else 10.2
		acceleration_rate = 4.2 if is_bus else 5.2
		brake_rate = 11.0 if is_bus else 12.5
		turn_speed_rad = 2.4 if is_bus else 2.8
		var stripe_mat := VehicleMeshBuilder.make_paint_material(Color(0.92, 0.48, 0.12) if is_bus else Color(0.18, 0.62, 0.36))
		VehicleMeshBuilder.populate_public_transport(
			visuals_root,
			[wheel_fl, wheel_fr, wheel_rl, wheel_rr],
			"CITY_BUS" if is_bus else "MINIBUS",
			_paint_mat,
			stripe_mat,
			VehicleMeshBuilder.mat_headlight,
			_tail_mat,
			_rev_mat
		)
		var col_shape := $CollisionShape3D.shape as BoxShape3D
		if col_shape:
			col_shape.size = Vector3(2.25, 2.2, 7.1) if is_bus else Vector3(1.95, 1.9, 4.8)
		forward_ray.position.z = -3.7 if is_bus else -2.55
	else:
		var type_key := "SEDAN"
		match v_type:
			VehicleType.SEDAN:
				cruise_speed = 11.0
				type_key = "SEDAN"
			VehicleType.HATCHBACK:
				cruise_speed = 10.0
				type_key = "HATCHBACK"
			VehicleType.DELIVERY:
				cruise_speed = 8.8
				type_key = "DELIVERY"

		VehicleMeshBuilder.populate_detailed_vehicle(
			visuals_root,
			[wheel_fl, wheel_fr, wheel_rl, wheel_rr],
			type_key,
			_paint_mat,
			_tail_mat,
			_rev_mat
		)

	_veh_audio = VehicleAudioScript.new()
	_veh_audio.name = "VehicleAudio"
	add_child(_veh_audio)
	var eng_clip := "moto_engine" if v_type == VehicleType.MOTORCYCLE else ("erick_motor" if v_type == VehicleType.ERICKSHAW else "sedan_engine")
	var hrn_clip := "horn_moto" if v_type == VehicleType.MOTORCYCLE else ("horn_erick" if v_type == VehicleType.ERICKSHAW else "horn_car")
	_veh_audio.setup(eng_clip, hrn_clip, true)

func assign_route(points: PackedVector3Array, start_idx: int, signal_nodes: Array[Node3D]) -> void:
	_route_points = points
	_route_index = clampi(start_idx, 0, maxi(0, points.size() - 1))
	_signals = signal_nodes
	if _route_points.size() > 1:
		global_position = _route_points[_route_index] + Vector3(0.0, 0.15, 0.0)
		_route_index = (_route_index + 1) % _route_points.size()
		var to_next := _route_points[_route_index] - global_position
		to_next.y = 0.0
		if to_next.length_squared() > 0.01:
			rotation.y = atan2(-to_next.x, -to_next.z)
		current_state = AIState.ACCELERATING
	else:
		current_state = AIState.IDLE

func set_active_in_world(active: bool) -> void:
	visible = active
	set_physics_process(active)
	$CollisionShape3D.disabled = not active
	forward_ray.enabled = active

func set_player_distance(dist: float) -> void:
	_distance_to_player = dist

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0

	if _route_points.is_empty():
		current_state = AIState.IDLE
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return

	if current_state == AIState.WAITING:
		_wait_timer -= delta
		_current_speed = move_toward(_current_speed, 0.0, brake_rate * delta)
		if _wait_timer <= 0.0:
			current_state = AIState.ACCELERATING

	if vehicle_type == VehicleType.CITY_BUS or vehicle_type == VehicleType.MINIBUS:
		if _bus_stop_positions.is_empty():
			var bsm := get_node_or_null("../../BusStopManager")
			if bsm:
				_bus_stop_positions = bsm.stop_positions
		if _bus_stop_cooldown > 0.0:
			_bus_stop_cooldown -= delta
		if _bus_stop_wait > 0.0:
			_bus_stop_wait -= delta
			_current_speed = move_toward(_current_speed, 0.0, brake_rate * delta)
			current_state = AIState.WAITING
			velocity.x = 0.0
			velocity.z = 0.0
			move_and_slide()
			return
		elif _bus_stop_cooldown <= 0.0:
			for sp: Vector3 in _bus_stop_positions:
				if global_position.distance_to(sp) <= 9.5:
					_bus_stop_wait = 3.5
					_bus_stop_cooldown = 18.0
					current_state = AIState.WAITING
					return

	var target: Vector3 = _route_points[_route_index]
	var to_target := target - global_position
	to_target.y = 0.0
	if to_target.length() <= waypoint_reach_dist:
		_route_index = (_route_index + 1) % _route_points.size()
		target = _route_points[_route_index]
		to_target = target - global_position
		to_target.y = 0.0

	var desired_dir := to_target.normalized() if to_target.length_squared() > 0.001 else -global_transform.basis.z
	var target_yaw := atan2(-desired_dir.x, -desired_dir.z)
	var angle_diff := wrapf(target_yaw - rotation.y, -PI, PI)

	# Check forward obstacle & traffic signal
	var must_stop := false
	var should_slow := false

	if forward_ray.is_colliding():
		var col_pt := forward_ray.get_collision_point()
		var obs_dist := global_position.distance_to(col_pt)
		var stop_gap: float = 7.2 if vehicle_type == VehicleType.CITY_BUS else 5.8
		var slow_gap: float = 12.5 if vehicle_type == VehicleType.CITY_BUS else 10.0
		if obs_dist < stop_gap:
			must_stop = true
		elif obs_dist < slow_gap:
			should_slow = true

	if not must_stop:
		if _distance_to_player > 130.0:
			_signal_check_timer += delta
			if _signal_check_timer >= 0.25:
				_signal_check_timer = 0.0
				_cached_signal_stop = _should_stop_for_signal(desired_dir)
			must_stop = _cached_signal_stop
		else:
			must_stop = _should_stop_for_signal(desired_dir)

	var target_speed := cruise_speed
	if must_stop:
		target_speed = 0.0
	elif should_slow:
		target_speed = cruise_speed * 0.4
	elif absf(angle_diff) > 0.32:
		target_speed = cruise_speed * 0.55

	if _current_speed > target_speed + 0.3:
		_current_speed = move_toward(_current_speed, target_speed, brake_rate * delta)
		current_state = AIState.STOPPED if (_current_speed < 0.25 and must_stop) else AIState.BRAKING
	elif _current_speed < target_speed - 0.3:
		_current_speed = move_toward(_current_speed, target_speed, acceleration_rate * delta)
		current_state = AIState.TURNING if absf(angle_diff) > 0.32 else AIState.ACCELERATING
	else:
		_current_speed = target_speed
		if _current_speed < 0.25:
			current_state = AIState.STOPPED
		elif absf(angle_diff) > 0.32:
			current_state = AIState.TURNING
		else:
			current_state = AIState.CRUISING

	if _current_speed > 0.3:
		rotation.y = lerp_angle(rotation.y, target_yaw, clampf(turn_speed_rad * delta, 0.0, 1.0))

	var fwd := -global_transform.basis.z
	velocity.x = fwd.x * _current_speed
	velocity.z = fwd.z * _current_speed
	move_and_slide()

	# Stuck recovery (if supposed to move but blocked > 4.0s)
	if not must_stop and target_speed > 1.0 and global_position.distance_squared_to(_last_pos) < 0.002:
		_stuck_timer += delta
		if _stuck_timer > 4.0:
			_stuck_timer = 0.0
			_route_index = (_route_index + 1) % _route_points.size()
			global_position += Vector3(0.0, 0.2, 0.0)
	else:
		_stuck_timer = 0.0
	_last_pos = global_position

	if _distance_to_player <= 120.0:
		_update_visuals(delta, angle_diff)
	if _veh_audio:
		var spd_kmh := _current_speed * 3.6
		var is_brk := (current_state == AIState.BRAKING)
		_veh_audio.update_state(spd_kmh, is_brk, visible and _distance_to_player <= 45.0, delta)

func _should_stop_for_signal(move_dir: Vector3) -> bool:
	for sig: Node3D in _signals:
		if not is_instance_valid(sig):
			continue
		var to_sig := sig.global_position - global_position
		to_sig.y = 0.0
		var dist := to_sig.length()
		if dist > 8.5 and dist < 17.0 and to_sig.normalized().dot(move_dir) > 0.7:
			var sig_state: int = sig.get_state_for_direction(move_dir)
			if sig_state != 0: # Not GREEN (RED or YELLOW)
				return true
			if sig.is_intersection_occupied(self):
				return true
	return false

func _update_visuals(delta: float, angle_diff: float) -> void:
	var steer_vis := clampf(angle_diff, -0.5, 0.5)
	wheel_fl.rotation.y = steer_vis
	wheel_fr.rotation.y = steer_vis
	var spin := (_current_speed / 0.36) * delta
	for w: Node3D in [wheel_fl, wheel_fr, wheel_rl, wheel_rr]:
		var m := w.get_child(0) as Node3D
		if m:
			m.rotate_x(-spin)

	var brake_on := (current_state == AIState.BRAKING or current_state == AIState.STOPPED)
	if _tail_mat:
		_tail_mat.emission_energy_multiplier = 1.6 if brake_on else 0.35

func is_stopped_at_bus_stop() -> bool:
	return _bus_stop_wait > 0.0 and _current_speed < 0.8

func get_state_name() -> String:
	match current_state:
		AIState.IDLE: return "IDLE"
		AIState.ACCELERATING: return "ACCELERATING"
		AIState.CRUISING: return "CRUISING"
		AIState.BRAKING: return "BRAKING"
		AIState.STOPPED: return "STOPPED"
		AIState.TURNING: return "TURNING"
		AIState.WAITING: return "WAITING"
	return "UNKNOWN"
