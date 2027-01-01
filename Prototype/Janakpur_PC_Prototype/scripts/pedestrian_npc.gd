extends CharacterBody3D
## Upgraded Janakpur Pedestrian NPC (Phase 14):
## 8-state street-life AI (WALKING, IDLE, WAITING, TALKING, SHOPPING,
## LOOKING_AROUND, CROSSING_ROAD, INTERACTING), vehicle-aware safety,
## procedural limb/head/gesture animations, rain umbrella support, and varied dialogue.

const NPCMeshBuilder := preload("res://scripts/npc_mesh_builder.gd")

enum NPCState {
	WALKING,
	IDLE,
	WAITING,
	TALKING,
	SHOPPING,
	LOOKING_AROUND,
	CROSSING_ROAD,
	INTERACTING
}

@export var walk_speed: float = 1.65
@export var run_speed: float = 3.4
@export var turn_speed: float = 6.5
@export var waypoint_reach_dist: float = 1.1

@onready var visual_root: Node3D = $VisualRoot
@onready var obstacle_ray: RayCast3D = $ObstacleRay

var npc_id: String = "Citizen_01"
var npc_display_name: String = "Janakpur Resident"
var dialogue_lines: Array[String] = ["Namaskar! Welcome to Janakpurdham."]
var current_state: NPCState = NPCState.WALKING
var is_crosswalk_route: bool = false
var is_stationary_role: bool = false
var is_running_now: bool = false

var _parts: Dictionary = {}
var _torso: Node3D
var _head_pivot: Node3D
var _left_arm: Node3D
var _right_arm: Node3D
var _left_leg: Node3D
var _right_leg: Node3D
var _umbrella: Node3D

var _route_points: PackedVector3Array = PackedVector3Array()
var _route_index: int = 0
var _route_direction: int = 1
var _state_timer: float = 0.0
var _anim_phase: float = 0.0
var _stuck_timer: float = 0.0
var _last_pos: Vector3 = Vector3.ZERO
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _interact_target: Node3D = null
var _distance_to_player: float = 0.0
var _dialogue_idx: int = 0
var _is_raining: bool = false
var _is_night: bool = false
var _lod_tick: int = 0
var _settled_on_floor: bool = false
var _greet_timer: float = 0.0

func _ready() -> void:
	_last_pos = global_position
	obstacle_ray.enabled = true

func configure_character(
		id_str: String,
		d_name: String,
		lines: Array[String],
		height_scale: float,
		style: int,
		hair_var: int,
		skin_idx: int,
		top_mat: Material,
		bottom_mat: Material,
		has_paag: bool,
		has_umbrella: bool
	) -> void:
	npc_id = id_str
	npc_display_name = d_name
	dialogue_lines = lines
	visual_root.scale = Vector3(1.0, height_scale, 1.0)
	_parts = NPCMeshBuilder.populate_humanoid(
		visual_root, style, hair_var, skin_idx, top_mat, bottom_mat, has_paag, has_umbrella
	)
	_torso = _parts.get("torso")
	_head_pivot = _parts.get("head_pivot")
	_left_arm = _parts.get("left_arm")
	_right_arm = _parts.get("right_arm")
	_left_leg = _parts.get("left_leg")
	_right_leg = _parts.get("right_leg")
	_umbrella = _parts.get("umbrella")

func assign_route(points: PackedVector3Array, start_idx: int = 0, crosswalk: bool = false, stationary: bool = false) -> void:
	_route_points = points
	_route_index = clampi(start_idx, 0, maxi(0, points.size() - 1))
	_route_direction = 1
	is_crosswalk_route = crosswalk
	is_stationary_role = stationary

	if _route_points.size() > 0:
		global_position = _route_points[_route_index] + Vector3(0.0, 0.2, 0.0)
		if stationary:
			current_state = NPCState.SHOPPING
			_state_timer = randf_range(3.0, 6.0)
		else:
			_advance_waypoint_index()
			current_state = NPCState.CROSSING_ROAD if crosswalk else NPCState.WALKING
	else:
		current_state = NPCState.IDLE

func set_environment_state(raining: bool, night: bool) -> void:
	_is_raining = raining
	_is_night = night
	if _umbrella:
		_umbrella.visible = raining
	is_running_now = raining and not is_stationary_role and not is_crosswalk_route

func set_active_in_world(active: bool) -> void:
	visible = active
	set_physics_process(active)
	$CollisionShape3D.disabled = not active
	obstacle_ray.enabled = active

func set_player_distance(dist: float) -> void:
	_distance_to_player = dist

func _physics_process(delta: float) -> void:
	_lod_tick = (_lod_tick + 1) % 3
	var is_far := _distance_to_player > 110.0
	if obstacle_ray:
		var want_ray := (not is_stationary_role) and ((not is_far) or is_crosswalk_route)
		if obstacle_ray.enabled != want_ray:
			obstacle_ray.enabled = want_ray

	if not is_on_floor():
		velocity.y -= _gravity * delta
		_settled_on_floor = false
	else:
		velocity.y = 0.0

	match current_state:
		NPCState.IDLE:
			velocity.x = 0.0
			velocity.z = 0.0
			_state_timer -= delta
			if _state_timer <= 0.0 and not is_stationary_role and not _is_night:
				current_state = NPCState.WALKING
		NPCState.WAITING, NPCState.LOOKING_AROUND, NPCState.TALKING, NPCState.SHOPPING:
			velocity.x = 0.0
			velocity.z = 0.0
			_state_timer -= delta
			if _state_timer <= 0.0:
				if is_stationary_role:
					# Cycle between SHOPPING, TALKING, and LOOKING_AROUND at stalls
					var r := randi() % 3
					current_state = [NPCState.SHOPPING, NPCState.TALKING, NPCState.LOOKING_AROUND][r]
					_state_timer = randf_range(3.0, 6.0)
				else:
					# If waiting for a vehicle, re-check obstacle ray first
					if obstacle_ray.is_colliding() and _is_vehicle_ahead():
						_state_timer = 0.6
					else:
						current_state = NPCState.CROSSING_ROAD if is_crosswalk_route else NPCState.WALKING
		NPCState.INTERACTING:
			velocity.x = 0.0
			velocity.z = 0.0
			if _interact_target:
				var to_player := _interact_target.global_position - global_position
				to_player.y = 0.0
				if to_player.length_squared() > 0.01:
					var target_yaw := atan2(-to_player.x, -to_player.z)
					rotation.y = lerp_angle(rotation.y, target_yaw, clampf(turn_speed * delta, 0.0, 1.0))
		NPCState.WALKING, NPCState.CROSSING_ROAD:
			if not is_far or _lod_tick == 0:
				_process_navigation(delta * (3.0 if is_far else 1.0))

	if absf(velocity.x) > 0.001 or absf(velocity.z) > 0.001 or not is_on_floor():
		_settled_on_floor = false
		move_and_slide()
	elif not _settled_on_floor:
		_settled_on_floor = true
		move_and_slide()

	if _distance_to_player <= 75.0:
		_update_procedural_animation(delta)

func _is_vehicle_ahead() -> bool:
	if not obstacle_ray.is_colliding():
		return false
	var col := obstacle_ray.get_collider()
	if col is CollisionObject3D:
		return ((col as CollisionObject3D).collision_layer & 4) != 0
	return false

func _process_navigation(delta: float) -> void:
	if _route_points.is_empty():
		current_state = NPCState.IDLE
		return

	# Yield immediately to approaching vehicles
	if _is_vehicle_ahead():
		current_state = NPCState.WAITING
		_state_timer = 0.8
		velocity.x = 0.0
		velocity.z = 0.0
		return

	# Yield to closed railway crossing at (0, 0, -235)
	var rail_mgr := get_node_or_null("../../RailwayManager")
	if rail_mgr and rail_mgr.has_method("is_crossing_closed") and rail_mgr.is_crossing_closed():
		if absf(global_position.x) <= 22.0 and absf(global_position.z - (-235.0)) <= 16.0:
			current_state = NPCState.WAITING
			_state_timer = 0.8
			velocity.x = 0.0
			velocity.z = 0.0
			return

	var target: Vector3 = _route_points[_route_index]
	var to_target := target - global_position
	to_target.y = 0.0
	var dist := to_target.length()

	if dist <= waypoint_reach_dist:
		_advance_waypoint_index()
		if is_crosswalk_route:
			current_state = NPCState.WAITING
			_state_timer = randf_range(0.7, 1.3)
		elif randf() < 0.30:
			current_state = NPCState.LOOKING_AROUND if randf() < 0.5 else NPCState.WAITING
			_state_timer = randf_range(1.5, 3.0)
		elif _is_night and randf() < 0.45:
			current_state = NPCState.IDLE
			_state_timer = randf_range(3.0, 6.0)
		return

	var desired_dir := to_target.normalized()

	# Building / static obstacle avoidance
	if obstacle_ray.is_colliding() and not _is_vehicle_ahead():
		var col_obj := obstacle_ray.get_collider()
		if col_obj != self:
			desired_dir = (desired_dir + global_transform.basis.x * 0.85).normalized()

	var target_yaw := atan2(-desired_dir.x, -desired_dir.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, clampf(turn_speed * delta, 0.0, 1.0))

	var spd := run_speed if is_running_now else (walk_speed * (1.25 if current_state == NPCState.CROSSING_ROAD else 1.0))
	velocity.x = desired_dir.x * spd
	velocity.z = desired_dir.z * spd

	if global_position.distance_squared_to(_last_pos) < 0.0004:
		_stuck_timer += delta
		if _stuck_timer > 2.2:
			_stuck_timer = 0.0
			_route_direction *= -1
			_advance_waypoint_index()
	else:
		_stuck_timer = 0.0
	_last_pos = global_position

func _advance_waypoint_index() -> void:
	if _route_points.size() <= 1:
		return
	_route_index += _route_direction
	if _route_index >= _route_points.size():
		_route_index = _route_points.size() - 2
		_route_direction = -1
	elif _route_index < 0:
		_route_index = 1
		_route_direction = 1

func _update_procedural_animation(delta: float) -> void:
	if _left_leg == null or _right_leg == null:
		return

	if current_state == NPCState.WALKING or current_state == NPCState.CROSSING_ROAD:
		var freq := 9.5 if is_running_now else 6.8
		var amp := 0.72 if is_running_now else 0.52
		_anim_phase += delta * freq
		var swing := sin(_anim_phase) * amp
		_left_leg.rotation.x = swing
		_right_leg.rotation.x = -swing
		_left_arm.rotation.x = -swing * 0.75
		_right_arm.rotation.x = deg_to_rad(55.0) if _is_raining and _umbrella else (swing * 0.75)
		visual_root.position.y = absf(sin(_anim_phase)) * 0.038
		_torso.rotation.z = sin(_anim_phase) * 0.03
		_head_pivot.rotation.y = move_toward(_head_pivot.rotation.y, 0.0, 4.0 * delta)
	elif current_state == NPCState.TALKING or current_state == NPCState.INTERACTING:
		_anim_phase += delta * 4.5
		if _greet_timer > 0.0:
			_greet_timer = maxf(0.0, _greet_timer - delta)
		_left_leg.rotation.x = move_toward(_left_leg.rotation.x, 0.0, 6.0 * delta)
		_right_leg.rotation.x = move_toward(_right_leg.rotation.x, 0.0, 6.0 * delta)
		var greet_lift := deg_to_rad(68.0) if _greet_timer > 0.0 else 0.0
		_left_arm.rotation.x = deg_to_rad(18.0) + sin(_anim_phase) * 0.25 + greet_lift * 0.5
		_right_arm.rotation.x = deg_to_rad(55.0) if _is_raining and _umbrella else (deg_to_rad(28.0) - sin(_anim_phase * 1.2) * 0.30 + greet_lift)
		_head_pivot.rotation.y = sin(_anim_phase * 0.6) * 0.14
		visual_root.position.y = sin(_anim_phase * 0.8) * 0.012
	elif current_state == NPCState.SHOPPING:
		_anim_phase += delta * 3.0
		_left_leg.rotation.x = move_toward(_left_leg.rotation.x, 0.0, 6.0 * delta)
		_right_leg.rotation.x = move_toward(_right_leg.rotation.x, 0.0, 6.0 * delta)
		_right_arm.rotation.x = deg_to_rad(55.0) if _is_raining and _umbrella else (deg_to_rad(35.0) + sin(_anim_phase) * 0.18)
		_left_arm.rotation.x = move_toward(_left_arm.rotation.x, 0.0, 5.0 * delta)
		_head_pivot.rotation.y = sin(_anim_phase * 0.7) * 0.20
	elif current_state == NPCState.LOOKING_AROUND:
		_anim_phase += delta * 2.2
		_left_leg.rotation.x = move_toward(_left_leg.rotation.x, 0.0, 6.0 * delta)
		_right_leg.rotation.x = move_toward(_right_leg.rotation.x, 0.0, 6.0 * delta)
		_left_arm.rotation.x = move_toward(_left_arm.rotation.x, 0.0, 5.0 * delta)
		_right_arm.rotation.x = deg_to_rad(55.0) if _is_raining and _umbrella else move_toward(_right_arm.rotation.x, 0.0, 5.0 * delta)
		_head_pivot.rotation.y = sin(_anim_phase) * 0.48
	else:
		_anim_phase += delta * 2.0
		_left_leg.rotation.x = move_toward(_left_leg.rotation.x, 0.0, 5.0 * delta)
		_right_leg.rotation.x = move_toward(_right_leg.rotation.x, 0.0, 5.0 * delta)
		_left_arm.rotation.x = move_toward(_left_arm.rotation.x, 0.0, 5.0 * delta)
		_right_arm.rotation.x = deg_to_rad(55.0) if _is_raining and _umbrella else move_toward(_right_arm.rotation.x, 0.0, 5.0 * delta)
		_head_pivot.rotation.y = move_toward(_head_pivot.rotation.y, 0.0, 4.0 * delta)
		visual_root.position.y = sin(_anim_phase) * 0.012

func start_interaction(player_node: Node3D) -> String:
	_interact_target = player_node
	current_state = NPCState.INTERACTING
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx_3d("npc_greet", global_position + Vector3(0, 1.4, 0), -10.0, 1.0, 24.0)
	_greet_timer = 1.15
	var line := dialogue_lines[_dialogue_idx % dialogue_lines.size()]
	_dialogue_idx += 1
	if _is_raining:
		line += " (Stay dry in this rain!)"
	elif _is_night:
		line += " (The streetlights look lovely tonight.)"
	return "%s: \"%s\"" % [npc_display_name, line]

func end_interaction() -> void:
	_interact_target = null
	if current_state == NPCState.INTERACTING:
		current_state = NPCState.SHOPPING if is_stationary_role else (NPCState.CROSSING_ROAD if is_crosswalk_route else NPCState.WALKING)

func get_state_name() -> String:
	match current_state:
		NPCState.WALKING: return "WALKING"
		NPCState.IDLE: return "IDLE"
		NPCState.WAITING: return "WAITING"
		NPCState.TALKING: return "TALKING"
		NPCState.SHOPPING: return "SHOPPING"
		NPCState.LOOKING_AROUND: return "LOOKING_AROUND"
		NPCState.CROSSING_ROAD: return "CROSSING_ROAD"
		NPCState.INTERACTING: return "INTERACTING"
	return "UNKNOWN"
