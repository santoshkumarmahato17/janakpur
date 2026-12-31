extends CharacterBody3D
## Modular Police & Emergency AI Vehicle (Phase 15).
## Supports POLICE_CAR, POLICE_MOTO, AMBULANCE, and FIRE_TRUCK.
## 7-state AI: PATROLLING, OBSERVING, INVESTIGATING, PURSUING, SEARCHING,
## RETURNING, RESPONDING_TO_INCIDENT.

const VehicleMeshBuilder := preload("res://scripts/vehicle_mesh_builder.gd")

enum EmergencyType { POLICE_CAR, POLICE_MOTO, AMBULANCE, FIRE_TRUCK }
enum PoliceState {
	PATROLLING,
	OBSERVING,
	INVESTIGATING,
	PURSUING,
	SEARCHING,
	RETURNING,
	RESPONDING_TO_INCIDENT
}

@export var patrol_speed: float = 10.0
@export var pursuit_speed: float = 15.5
@export var acceleration_rate: float = 8.5
@export var brake_rate: float = 16.0
@export var turn_speed_rad: float = 3.4
@export var ai_update_interval_near: float = 0.15
@export var ai_update_interval_far: float = 0.45
@export var ai_near_distance: float = 70.0

@onready var visuals_root: Node3D = $Visuals
@onready var wheel_fl: Node3D = $Wheel_FL
@onready var wheel_fr: Node3D = $Wheel_FR
@onready var wheel_rl: Node3D = $Wheel_RL
@onready var wheel_rr: Node3D = $Wheel_RR
@onready var forward_ray: RayCast3D = $ForwardRay

var unit_id: String = "Police_01"
var emergency_type: EmergencyType = EmergencyType.POLICE_CAR
var current_state: PoliceState = PoliceState.PATROLLING

var _route_points: PackedVector3Array = PackedVector3Array()
var _route_index: int = 0
var _signals: Array[Node3D] = []
var _wanted_mgr: Node3D = null
var _player: Node3D = null
var _current_speed: float = 0.0
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _light_red_mat: StandardMaterial3D
var _light_blue_mat: StandardMaterial3D
var _flash_timer: float = 0.0
var _flash_phase: bool = false
var _stuck_timer: float = 0.0
var _last_pos: Vector3 = Vector3.ZERO
var _search_timer: float = 0.0
var _distance_to_player: float = 0.0
var _is_parked_standby: bool = false
var _ai_timer: float = 0.0
var _last_wanted_level: int = -1
var _siren_was_active: bool = false
var _settled_on_floor: bool = false

func _ready() -> void:
	_last_pos = global_position
	forward_ray.enabled = not _is_parked_standby

func configure_unit(id_str: String, e_type: EmergencyType, standby: bool = false) -> void:
	unit_id = id_str
	emergency_type = e_type
	_is_parked_standby = standby

	_light_red_mat = StandardMaterial3D.new()
	_light_red_mat.albedo_color = Color(0.85, 0.1, 0.1)
	_light_red_mat.emission = Color(1.0, 0.1, 0.1)
	_light_red_mat.emission_energy_multiplier = 2.2

	_light_blue_mat = StandardMaterial3D.new()
	_light_blue_mat.albedo_color = Color(0.1, 0.35, 0.95)
	_light_blue_mat.emission = Color(0.15, 0.45, 1.0)
	_light_blue_mat.emission_energy_multiplier = 2.2

	var t_key := "POLICE_CAR"
	match e_type:
		EmergencyType.POLICE_CAR:
			t_key = "POLICE_CAR"
			patrol_speed = 10.5
			pursuit_speed = 16.0
		EmergencyType.POLICE_MOTO:
			t_key = "POLICE_MOTO"
			patrol_speed = 11.5
			pursuit_speed = 17.5
			wheel_fr.visible = false
			wheel_rr.visible = false
		EmergencyType.AMBULANCE:
			t_key = "AMBULANCE"
			patrol_speed = 9.5
			pursuit_speed = 13.5
		EmergencyType.FIRE_TRUCK:
			t_key = "FIRE_TRUCK"
			patrol_speed = 8.5
			pursuit_speed = 12.0

	VehicleMeshBuilder.populate_emergency_vehicle(
		visuals_root, [wheel_fl, wheel_fr, wheel_rl, wheel_rr],
		t_key, _light_red_mat, _light_blue_mat
	)

func assign_patrol(points: PackedVector3Array, start_idx: int, signal_nodes: Array[Node3D], w_mgr: Node3D, p_node: Node3D) -> void:
	_route_points = points
	_route_index = clampi(start_idx, 0, maxi(0, points.size() - 1))
	_signals = signal_nodes
	_wanted_mgr = w_mgr
	_player = p_node
	if _route_points.size() > 0:
		global_position = _route_points[_route_index] + Vector3(0.0, 0.15, 0.0)
		if _route_points.size() > 1 and not _is_parked_standby:
			_route_index = (_route_index + 1) % _route_points.size()
			var d := _route_points[_route_index] - global_position
			d.y = 0.0
			if d.length_squared() > 0.01:
				rotation.y = atan2(-d.x, -d.z)
	current_state = PoliceState.PATROLLING

func set_player_distance(d: float) -> void:
	_distance_to_player = d

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0

	if _wanted_mgr:
		var wl_now: int = _wanted_mgr.wanted_level
		_ai_timer += delta
		var interval: float = ai_update_interval_near if (_distance_to_player <= ai_near_distance or wl_now >= 3) else ai_update_interval_far
		if wl_now != _last_wanted_level or _ai_timer >= interval:
			var ai_dt: float = maxf(_ai_timer, delta)
			_ai_timer = 0.0
			_last_wanted_level = wl_now
			_update_ai_state(ai_dt)

	var is_emergency_active := current_state in [
		PoliceState.INVESTIGATING,
		PoliceState.PURSUING,
		PoliceState.SEARCHING,
		PoliceState.RESPONDING_TO_INCIDENT
	]

	if _is_parked_standby and not is_emergency_active:
		if forward_ray.enabled:
			forward_ray.enabled = false
		_update_siren_lights(delta, false)
		if _current_speed > 0.01 or not is_on_floor():
			_current_speed = move_toward(_current_speed, 0.0, brake_rate * delta)
			velocity.x = 0.0
			velocity.z = 0.0
			move_and_slide()
			_settled_on_floor = false
		elif not _settled_on_floor:
			velocity = Vector3.ZERO
			_settled_on_floor = true
		return

	if not forward_ray.enabled:
		forward_ray.enabled = true
	_settled_on_floor = false

	var target := _get_navigation_target()
	var to_target := target - global_position
	to_target.y = 0.0
	var dist_to_target := to_target.length()

	if current_state in [PoliceState.PATROLLING, PoliceState.RETURNING] and dist_to_target <= 2.8 and _route_points.size() > 1:
		_route_index = (_route_index + 1) % _route_points.size()
		target = _route_points[_route_index]
		to_target = target - global_position
		to_target.y = 0.0
		if current_state == PoliceState.RETURNING:
			current_state = PoliceState.PATROLLING

	var desired_dir := to_target.normalized() if to_target.length_squared() > 0.01 else -global_transform.basis.z
	var target_yaw := atan2(-desired_dir.x, -desired_dir.z)
	var angle_diff := wrapf(target_yaw - rotation.y, -PI, PI)

	var must_stop := false
	var should_slow := false
	if forward_ray.is_colliding():
		var col := forward_ray.get_collider()
		var obs_dist := global_position.distance_to(forward_ray.get_collision_point())
		# Do not stop for player during active pursuit unless very close
		var is_player_hit: bool = (col == _player) or (_player and _player.in_vehicle and col == _player.current_vehicle)
		if is_player_hit and current_state == PoliceState.PURSUING:
			if obs_dist < 4.0:
				must_stop = true
		else:
			if obs_dist < 5.5:
				must_stop = true
			elif obs_dist < 9.5:
				should_slow = true

	if not must_stop and not is_emergency_active and _should_stop_for_signal(desired_dir):
		must_stop = true

	var target_spd := pursuit_speed if (current_state == PoliceState.PURSUING or current_state == PoliceState.RESPONDING_TO_INCIDENT) else patrol_speed
	if must_stop:
		target_spd = 0.0
	elif should_slow:
		target_spd *= 0.45
	elif absf(angle_diff) > 0.35:
		target_spd *= 0.6

	if _current_speed > target_spd + 0.3:
		_current_speed = move_toward(_current_speed, target_spd, brake_rate * delta)
	elif _current_speed < target_spd - 0.3:
		_current_speed = move_toward(_current_speed, target_spd, acceleration_rate * delta)
	else:
		_current_speed = target_spd

	if _current_speed > 0.3:
		rotation.y = lerp_angle(rotation.y, target_yaw, clampf(turn_speed_rad * delta, 0.0, 1.0))

	var fwd := -global_transform.basis.z
	velocity.x = fwd.x * _current_speed
	velocity.z = fwd.z * _current_speed
	move_and_slide()

	# Anti-stuck recovery
	if not must_stop and target_spd > 1.0 and global_position.distance_squared_to(_last_pos) < 0.002:
		_stuck_timer += delta
		if _stuck_timer > 3.5:
			_stuck_timer = 0.0
			if _route_points.size() > 1:
				_route_index = (_route_index + 1) % _route_points.size()
			global_position += Vector3(0.0, 0.2, 0.0)
	else:
		_stuck_timer = 0.0
	_last_pos = global_position

	_update_siren_lights(delta, is_emergency_active)
	if _distance_to_player <= 120.0:
		_update_wheels(delta)

func _update_ai_state(delta: float) -> void:
	if _wanted_mgr == null or _player == null:
		return

	var wl: int = _wanted_mgr.wanted_level
	if wl == 0:
		if current_state != PoliceState.PATROLLING and current_state != PoliceState.RETURNING:
			current_state = PoliceState.RETURNING
		return

	# Ambulance & Fire Truck only dispatch on Level 4-5
	if emergency_type == EmergencyType.AMBULANCE or emergency_type == EmergencyType.FIRE_TRUCK:
		current_state = PoliceState.RESPONDING_TO_INCIDENT if wl >= 4 else PoliceState.PATROLLING
		return

	var has_los := false
	var max_r: float = float(_wanted_mgr.max_detection_range) + 4.0
	if global_position.distance_squared_to(_player.global_position) <= max_r * max_r:
		if _wanted_mgr.should_skip_redundant_los():
			has_los = true
		else:
			has_los = _wanted_mgr.has_line_of_sight_to_player(global_position + Vector3(0, 1.2, 0))
	if has_los:
		_wanted_mgr.notify_police_sighting(_player.global_position)
		if wl >= 3:
			current_state = PoliceState.PURSUING
		elif wl == 2:
			current_state = PoliceState.SEARCHING
		else:
			current_state = PoliceState.INVESTIGATING
	else:
		if current_state == PoliceState.PURSUING:
			current_state = PoliceState.SEARCHING
			_search_timer = 5.0
		elif current_state == PoliceState.SEARCHING:
			_search_timer -= delta
			if _search_timer <= 0.0 and wl <= 1:
				current_state = PoliceState.OBSERVING
		elif wl >= 3 and current_state == PoliceState.PATROLLING:
			current_state = PoliceState.SEARCHING

func _get_navigation_target() -> Vector3:
	if current_state == PoliceState.PURSUING and _player:
		return _player.global_position
	if current_state in [PoliceState.INVESTIGATING, PoliceState.SEARCHING, PoliceState.RESPONDING_TO_INCIDENT] and _wanted_mgr:
		return _wanted_mgr.last_known_player_pos
	if _route_points.size() > 0:
		return _route_points[_route_index]
	return global_position

func _should_stop_for_signal(move_dir: Vector3) -> bool:
	for sig: Node3D in _signals:
		if not is_instance_valid(sig):
			continue
		var to_sig := sig.global_position - global_position
		to_sig.y = 0.0
		var dist := to_sig.length()
		if dist > 8.5 and dist < 17.0 and to_sig.normalized().dot(move_dir) > 0.7:
			if sig.get_state_for_direction(move_dir) != 0:
				return true
			if sig.is_intersection_occupied(self):
				return true
	return false

func _update_siren_lights(delta: float, active: bool) -> void:
	if not active:
		if _siren_was_active:
			_siren_was_active = false
			if _light_red_mat:
				_light_red_mat.emission_enabled = false
			if _light_blue_mat:
				_light_blue_mat.emission_enabled = false
		return
	_siren_was_active = true
	if _distance_to_player > 180.0:
		return
	_flash_timer += delta
	if _flash_timer >= 0.22:
		_flash_timer = 0.0
		_flash_phase = not _flash_phase
		if _light_red_mat:
			_light_red_mat.emission_enabled = _flash_phase
		if _light_blue_mat:
			_light_blue_mat.emission_enabled = not _flash_phase

func _update_wheels(delta: float) -> void:
	var spin := (_current_speed / 0.34) * delta
	for w: Node3D in [wheel_fl, wheel_fr, wheel_rl, wheel_rr]:
		if w.visible and w.get_child_count() > 0:
			(w.get_child(0) as Node3D).rotate_x(-spin)

func get_state_name() -> String:
	match current_state:
		PoliceState.PATROLLING: return "PATROLLING"
		PoliceState.OBSERVING: return "OBSERVING"
		PoliceState.INVESTIGATING: return "INVESTIGATING"
		PoliceState.PURSUING: return "PURSUING"
		PoliceState.SEARCHING: return "SEARCHING"
		PoliceState.RETURNING: return "RETURNING"
		PoliceState.RESPONDING_TO_INCIDENT: return "RESPONDING_TO_INCIDENT"
	return "UNKNOWN"
