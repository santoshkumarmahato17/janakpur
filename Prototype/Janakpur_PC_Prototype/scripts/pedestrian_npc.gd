extends CharacterBody3D
## Modular pedestrian NPC with waypoint route following, obstacle avoidance,
## state machine (IDLE, WALKING, TURNING, WAITING, INTERACTING),
## procedural walk/idle animations, and player greeting interaction.

enum NPCState { IDLE, WALKING, TURNING, WAITING, INTERACTING }

@export var walk_speed: float = 1.65
@export var turn_speed: float = 6.0
@export var waypoint_reach_dist: float = 1.1

@onready var visual_root: Node3D = $VisualRoot
@onready var torso_mesh: MeshInstance3D = $VisualRoot/Torso
@onready var head_mesh: MeshInstance3D = $VisualRoot/Head
@onready var left_arm_pivot: Node3D = $VisualRoot/LeftArmPivot
@onready var right_arm_pivot: Node3D = $VisualRoot/RightArmPivot
@onready var left_leg_pivot: Node3D = $VisualRoot/LeftLegPivot
@onready var right_leg_pivot: Node3D = $VisualRoot/RightLegPivot
@onready var obstacle_ray: RayCast3D = $ObstacleRay

var npc_id: String = "Citizen_01"
var npc_display_name: String = "Janakpur Resident"
var greeting_text: String = "Namaskar! Welcome to Janakpurdham."
var current_state: NPCState = NPCState.IDLE

var _route_points: PackedVector3Array = PackedVector3Array()
var _route_index: int = 0
var _route_direction: int = 1
var _wait_timer: float = 0.0
var _anim_phase: float = 0.0
var _stuck_timer: float = 0.0
var _last_pos: Vector3 = Vector3.ZERO
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _interact_target: Node3D = null
var _distance_to_player: float = 0.0

func _ready() -> void:
	_last_pos = global_position
	obstacle_ray.enabled = true

func configure_appearance(id_str: String, d_name: String, greeting: String, height_scale: float, shirt_mat: Material, pants_mat: Material, skin_mat: Material) -> void:
	npc_id = id_str
	npc_display_name = d_name
	greeting_text = greeting
	visual_root.scale = Vector3(1.0, height_scale, 1.0)
	torso_mesh.material_override = shirt_mat
	head_mesh.material_override = skin_mat
	for p: Node3D in [left_arm_pivot, right_arm_pivot]:
		(p.get_child(0) as MeshInstance3D).material_override = shirt_mat
	for p: Node3D in [left_leg_pivot, right_leg_pivot]:
		(p.get_child(0) as MeshInstance3D).material_override = pants_mat

func assign_route(points: PackedVector3Array, start_idx: int = 0) -> void:
	_route_points = points
	_route_index = clampi(start_idx, 0, maxi(0, points.size() - 1))
	_route_direction = 1
	if _route_points.size() > 0:
		global_position = _route_points[_route_index] + Vector3(0.0, 0.2, 0.0)
		_advance_waypoint_index()
		current_state = NPCState.WALKING
	else:
		current_state = NPCState.IDLE

func set_active_in_world(active: bool) -> void:
	visible = active
	set_physics_process(active)
	$CollisionShape3D.disabled = not active
	obstacle_ray.enabled = active

func set_player_distance(dist: float) -> void:
	_distance_to_player = dist

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	else:
		velocity.y = 0.0

	match current_state:
		NPCState.IDLE:
			velocity.x = 0.0
			velocity.z = 0.0
		NPCState.WAITING:
			velocity.x = 0.0
			velocity.z = 0.0
			_wait_timer -= delta
			if _wait_timer <= 0.0:
				current_state = NPCState.WALKING
		NPCState.INTERACTING:
			velocity.x = 0.0
			velocity.z = 0.0
			if _interact_target:
				var to_player := _interact_target.global_position - global_position
				to_player.y = 0.0
				if to_player.length_squared() > 0.01:
					var target_yaw := atan2(-to_player.x, -to_player.z)
					rotation.y = lerp_angle(rotation.y, target_yaw, clampf(turn_speed * delta, 0.0, 1.0))
		NPCState.TURNING, NPCState.WALKING:
			_process_navigation(delta)

	move_and_slide()

	# Distance-based animation throttling: skip limb animation beyond 70m
	if _distance_to_player <= 70.0:
		_update_procedural_animation(delta)

func _process_navigation(delta: float) -> void:
	if _route_points.is_empty():
		current_state = NPCState.IDLE
		return

	var target: Vector3 = _route_points[_route_index]
	var to_target := target - global_position
	to_target.y = 0.0
	var dist := to_target.length()

	if dist <= waypoint_reach_dist:
		_advance_waypoint_index()
		if randf() < 0.25:
			current_state = NPCState.WAITING
			_wait_timer = randf_range(1.2, 2.8)
		else:
			current_state = NPCState.TURNING
		return

	var desired_dir := to_target.normalized()

	# Simple forward obstacle avoidance (buildings, vehicles)
	if obstacle_ray.is_colliding():
		var col_obj := obstacle_ray.get_collider()
		if col_obj != self:
			desired_dir = (desired_dir + global_transform.basis.x * 0.85).normalized()

	var target_yaw := atan2(-desired_dir.x, -desired_dir.z)
	var angle_diff := absf(wrapf(target_yaw - rotation.y, -PI, PI))
	rotation.y = lerp_angle(rotation.y, target_yaw, clampf(turn_speed * delta, 0.0, 1.0))

	if angle_diff > 0.65:
		current_state = NPCState.TURNING
		velocity.x = desired_dir.x * (walk_speed * 0.35)
		velocity.z = desired_dir.z * (walk_speed * 0.35)
	else:
		current_state = NPCState.WALKING
		velocity.x = desired_dir.x * walk_speed
		velocity.z = desired_dir.z * walk_speed

	# Anti-stuck safeguard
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
	if current_state == NPCState.WALKING or current_state == NPCState.TURNING:
		_anim_phase += delta * 6.5
		var swing := sin(_anim_phase) * 0.55
		left_leg_pivot.rotation.x = swing
		right_leg_pivot.rotation.x = -swing
		left_arm_pivot.rotation.x = -swing * 0.7
		right_arm_pivot.rotation.x = swing * 0.7
		visual_root.position.y = absf(sin(_anim_phase)) * 0.04
	else:
		_anim_phase += delta * 2.0
		left_leg_pivot.rotation.x = move_toward(left_leg_pivot.rotation.x, 0.0, 5.0 * delta)
		right_leg_pivot.rotation.x = move_toward(right_leg_pivot.rotation.x, 0.0, 5.0 * delta)
		left_arm_pivot.rotation.x = move_toward(left_arm_pivot.rotation.x, 0.0, 5.0 * delta)
		right_arm_pivot.rotation.x = move_toward(right_arm_pivot.rotation.x, 0.0, 5.0 * delta)
		visual_root.position.y = sin(_anim_phase) * 0.015

func start_interaction(player_node: Node3D) -> String:
	_interact_target = player_node
	current_state = NPCState.INTERACTING
	return "%s: \"%s\"" % [npc_display_name, greeting_text]

func end_interaction() -> void:
	_interact_target = null
	if current_state == NPCState.INTERACTING:
		current_state = NPCState.WALKING

func get_state_name() -> String:
	match current_state:
		NPCState.IDLE:
			return "IDLE"
		NPCState.WALKING:
			return "WALKING"
		NPCState.TURNING:
			return "TURNING"
		NPCState.WAITING:
			return "WAITING"
		NPCState.INTERACTING:
			return "INTERACTING"
	return "UNKNOWN"
