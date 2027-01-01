extends CharacterBody3D
## Modular third-person player controller for Janakpur Open World.
## Supports smooth WASD movement, walk/run, jump/gravity, building collision,
## camera-relative steering, and animation-ready state hooks.

const NPCMeshBuilder := preload("res://scripts/npc_mesh_builder.gd")

enum PlayerState { IDLE, WALK, RUN, JUMP }

signal state_changed(new_state: PlayerState)

@export_group("Movement")
@export var walk_speed: float = 5.5
@export var run_speed: float = 9.5
@export var ground_acceleration: float = 14.0
@export var ground_deceleration: float = 16.0
@export var air_control: float = 4.0
@export var turn_speed: float = 12.0

@export_group("Jump & Gravity")
@export var jump_velocity: float = 5.2
@export var gravity_multiplier: float = 1.0

@onready var visual_root: Node3D = $VisualRoot
@onready var camera_rig: Node3D = $CameraPivot
@onready var player_camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var body_collision: CollisionShape3D = $CollisionShape3D

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var current_state: PlayerState = PlayerState.IDLE
var _scripted_input: Vector2 = Vector2.ZERO
var _scripted_run: bool = false
var _use_scripted_input: bool = false
var in_vehicle: bool = false
var current_vehicle: Node3D = null
var nearby_vehicle: Node3D = null
var nearby_npc: Node3D = null
var nearby_shop: Dictionary = {}
var nearby_door: Node3D = null
var nearby_furniture: Node3D = null
var active_dialogue_npc: Node3D = null
var active_dialogue_text: String = ""
var active_interior_message: String = ""
var _mission_mgr: Node3D = null
var _shop_mgr: Node3D = null
var _interior_mgr: Node3D = null
var _railway_mgr: Node3D = null
var _bus_stop_mgr: Node3D = null
var _shop_ui: Control = null
var _footstep_timer: float = 0.0
var _anim_root: Node3D = null
var _p_torso: Node3D = null
var _p_head: Node3D = null
var _p_arm_l: Node3D = null
var _p_arm_r: Node3D = null
var _p_leg_l: Node3D = null
var _p_leg_r: Node3D = null
var _anim_phase: float = 0.0
var _was_on_floor: bool = true
var _landing_timer: float = 0.0

func _ready() -> void:
	_mission_mgr = get_node_or_null("../MissionManager")
	_shop_mgr = get_node_or_null("../ShopManager")
	_interior_mgr = get_node_or_null("../BuildingInteriorManager")
	_railway_mgr = get_node_or_null("../RailwayManager")
	_bus_stop_mgr = get_node_or_null("../BusStopManager")
	_shop_ui = get_node_or_null("../BenchmarkHUD/ShopUI")
	_build_humanoid_visuals()
	var args := OS.get_cmdline_user_args()
	if not ("--auto-phase5-test" in args or "--auto-phase6-test" in args or "--auto-phase7-test" in args or "--auto-phase8-test" in args or "--auto-phase9-test" in args or "--auto-phase95-visuals" in args or "--auto-phase95-gameplay" in args or "--auto-phase10-visuals" in args or "--auto-phase11-visuals" in args or "--auto-phase12-test" in args or "--auto-phase12-visuals" in args or "--auto-phase13-test" in args or "--auto-phase13-visuals" in args or "--auto-phase14-test" in args or "--auto-phase14-visuals" in args or "--auto-phase15-test" in args or "--auto-phase15-visuals" in args or "--auto-phase16-test" in args or "--auto-phase16-visuals" in args or "--auto-phase17-test" in args or "--auto-phase17-visuals" in args or "--auto-phase18-soak" in args or "--auto-phase19-test" in args or "--auto-phase19-cross-load" in args or "--auto-phase20-test" in args or "--auto-phase21-test" in args or "--auto-phase21-visuals" in args or "--auto-phase22-test" in args or "--auto-phase23-test" in args or "--auto-phase23-visuals" in args or "--auto-phase24-test" in args or "--auto-phase24-visuals" in args or "--auto-phase25-test" in args or "--auto-phase25-visuals" in args or "--auto-phase26-test" in args or "--auto-phase26-visuals" in args or "--auto-phase27-test" in args or "--auto-phase27-visuals" in args or "--auto-phase27-5-test" in args or "--auto-phase27-5-visuals" in args or "--auto-clarity-visuals" in args or "--auto-phase29-test" in args or "--auto-phase29-visuals" in args or "--auto-phase30-test" in args or "--auto-phase30-visuals" in args or "--auto-phase31-test" in args or "--auto-phase31-visuals" in args or "--auto-phase32-test" in args or "--auto-phase32-visuals" in args):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build_humanoid_visuals() -> void:
	var old_body := visual_root.get_node_or_null("BodyMesh")
	if old_body:
		old_body.visible = false
	var old_visor := visual_root.get_node_or_null("ForwardVisor")
	if old_visor:
		old_visor.visible = false
	_anim_root = Node3D.new()
	_anim_root.name = "PlayerHumanoid"
	_anim_root.position.y = -0.9
	visual_root.add_child(_anim_root)
	var top_mat := StandardMaterial3D.new()
	top_mat.albedo_color = Color(0.84, 0.34, 0.20)
	top_mat.roughness = 0.72
	var bot_mat := StandardMaterial3D.new()
	bot_mat.albedo_color = Color(0.18, 0.22, 0.30)
	bot_mat.roughness = 0.80
	var parts: Dictionary = NPCMeshBuilder.populate_humanoid(
		_anim_root, NPCMeshBuilder.ClothingStyle.CASUAL_SHIRT, 0, 0, top_mat, bot_mat, false, false
	)
	_p_torso = parts.get("torso")
	_p_head = parts.get("head_pivot")
	_p_arm_l = parts.get("left_arm")
	_p_arm_r = parts.get("right_arm")
	_p_leg_l = parts.get("left_leg")
	_p_leg_r = parts.get("right_leg")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if active_interior_message != "":
			active_interior_message = ""
			return
		if active_dialogue_npc:
			close_npc_dialogue()
			return
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed("interact"):
		if in_vehicle and current_vehicle:
			current_vehicle.exit_vehicle()
		elif not in_vehicle:
			if nearby_vehicle:
				close_npc_dialogue()
				current_vehicle = nearby_vehicle
				nearby_vehicle.enter_vehicle(self)
			elif _mission_mgr and _mission_mgr.try_collect_nearby_package():
				close_npc_dialogue()
			elif active_dialogue_npc:
				if _mission_mgr and _mission_mgr.awaiting_accept_npc == active_dialogue_npc.npc_display_name:
					_mission_mgr.accept_mission_from_npc(active_dialogue_npc.npc_display_name)
				close_npc_dialogue()
			elif nearby_npc:
				open_npc_dialogue(nearby_npc)
			elif nearby_door and _interior_mgr:
				active_interior_message = ""
				_interior_mgr.handle_door_interaction(nearby_door, self)
			elif _railway_mgr and (_railway_mgr.is_player_on_train() or _railway_mgr.can_board_train(global_position) or _railway_mgr.is_near_station_info(global_position)):
				var r_msg: String = _railway_mgr.try_board_or_exit(self)
				if r_msg != "":
					active_interior_message = r_msg
			elif _bus_stop_mgr and _bus_stop_mgr.is_player_on_bus():
				if _bus_stop_mgr.exit_bus(self):
					active_interior_message = "Exited public transport bus."
				else:
					active_interior_message = "Wait for bus to stop before exiting."
			elif _bus_stop_mgr:
				var b_veh: CharacterBody3D = _bus_stop_mgr.find_boardable_bus(global_position)
				if b_veh and _bus_stop_mgr.board_bus(self, b_veh):
					active_interior_message = "Boarded public transport! Press [E] at a stop to exit."
			elif nearby_furniture:
				var f_res: Dictionary = nearby_furniture.interact()
				var s_id: String = str(f_res.get("shop_id", ""))
				if s_id != "" and _shop_mgr and _shop_ui:
					var sh: Dictionary = _shop_mgr.get_shop(s_id)
					if not sh.is_empty():
						_shop_ui.open_shop(sh)
				else:
					active_interior_message = str(f_res.get("message", ""))
			elif not nearby_shop.is_empty() and _shop_ui:
				_shop_ui.open_shop(nearby_shop)

func open_npc_dialogue(npc: Node3D) -> void:
	if in_vehicle or npc == null:
		return
	active_dialogue_npc = npc
	var m_text := ""
	if _mission_mgr:
		m_text = _mission_mgr.handle_npc_interaction(npc.npc_display_name)
	if m_text != "":
		npc.start_interaction(self)
		active_dialogue_text = "%s: %s" % [npc.npc_display_name, m_text]
	else:
		active_dialogue_text = npc.start_interaction(self)

func close_npc_dialogue() -> void:
	if active_dialogue_npc:
		active_dialogue_npc.end_interaction()
	active_dialogue_npc = null
	active_dialogue_text = ""

func set_vehicle_occupied(occupied: bool) -> void:
	in_vehicle = occupied
	if not occupied:
		current_vehicle = null
	visible = not occupied
	body_collision.disabled = occupied
	set_physics_process(not occupied)
	camera_rig.set_physics_process(not occupied)
	camera_rig.set_process_unhandled_input(not occupied)
	player_camera.current = not occupied
	if occupied:
		velocity = Vector3.ZERO

func _physics_process(delta: float) -> void:
	var on_ground := is_on_floor()

	if not on_ground:
		velocity.y -= _gravity * gravity_multiplier * delta

	if not _use_scripted_input and Input.is_action_just_pressed("jump") and on_ground:
		velocity.y = jump_velocity
		on_ground = false

	var input_dir: Vector2 = _scripted_input if _use_scripted_input else Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var is_running: bool = _scripted_run if _use_scripted_input else Input.is_action_pressed("sprint")

	var cam_basis: Basis = camera_rig.get_horizontal_basis()
	var move_dir: Vector3 = (cam_basis * Vector3(input_dir.x, 0.0, input_dir.y))
	move_dir.y = 0.0
	if move_dir.length_squared() > 0.001:
		move_dir = move_dir.normalized()

	var target_speed: float = run_speed if is_running else walk_speed
	var target_vx: float = move_dir.x * target_speed
	var target_vz: float = move_dir.z * target_speed

	var accel: float = ground_acceleration if (move_dir != Vector3.ZERO and on_ground) else (ground_deceleration if on_ground else air_control)
	velocity.x = move_toward(velocity.x, target_vx, accel * delta)
	velocity.z = move_toward(velocity.z, target_vz, accel * delta)

	if move_dir != Vector3.ZERO:
		var target_angle := atan2(-move_dir.x, -move_dir.z)
		visual_root.rotation.y = lerp_angle(visual_root.rotation.y, target_angle, clampf(turn_speed * delta, 0.0, 1.0))

	move_and_slide()
	if not _was_on_floor and is_on_floor():
		_landing_timer = 0.22
	_was_on_floor = is_on_floor()
	if _landing_timer > 0.0:
		_landing_timer = maxf(0.0, _landing_timer - delta)
	_update_animation_state(move_dir != Vector3.ZERO, is_running)
	_update_humanoid_animation(delta, is_running)
	if on_ground and move_dir != Vector3.ZERO:
		_footstep_timer += delta
		var step_iv := 0.28 if is_running else 0.42
		if _footstep_timer >= step_iv:
			_footstep_timer = 0.0
			var am := get_node_or_null("/root/AudioManager")
			if am:
				am.play_sfx_2d("footstep", -18.0, randf_range(0.92, 1.08))
	else:
		_footstep_timer = 0.25

func _update_animation_state(has_move_input: bool, is_running: bool) -> void:
	var next_state := PlayerState.IDLE
	if not is_on_floor():
		next_state = PlayerState.JUMP
	elif has_move_input:
		next_state = PlayerState.RUN if is_running else PlayerState.WALK

	if next_state != current_state:
		current_state = next_state
		state_changed.emit(current_state)

func _update_humanoid_animation(delta: float, is_running: bool) -> void:
	if _p_leg_l == null or _p_leg_r == null:
		return
	var horiz_spd := Vector2(velocity.x, velocity.z).length()
	if not is_on_floor():
		_p_leg_l.rotation.x = lerp_angle(_p_leg_l.rotation.x, 0.35, 10.0 * delta)
		_p_leg_r.rotation.x = lerp_angle(_p_leg_r.rotation.x, -0.25, 10.0 * delta)
		_p_arm_l.rotation.x = lerp_angle(_p_arm_l.rotation.x, -0.45, 10.0 * delta)
		_p_arm_r.rotation.x = lerp_angle(_p_arm_r.rotation.x, 0.35, 10.0 * delta)
		_p_torso.rotation.x = lerp_angle(_p_torso.rotation.x, 0.06, 8.0 * delta)
	elif horiz_spd > 0.35:
		var freq: float = clampf(horiz_spd * (1.2 if is_running else 1.35), 5.0, 12.0)
		var amp: float = 0.78 if is_running else 0.52
		_anim_phase += delta * freq
		var swing := sin(_anim_phase) * amp
		_p_leg_l.rotation.x = swing
		_p_leg_r.rotation.x = -swing
		_p_arm_l.rotation.x = -swing * 0.8
		_p_arm_r.rotation.x = swing * 0.8
		_p_torso.rotation.x = lerp_angle(_p_torso.rotation.x, -0.10 if is_running else -0.03, 10.0 * delta)
		_anim_root.position.y = -0.9 + absf(sin(_anim_phase)) * (0.05 if is_running else 0.03)
	else:
		_anim_phase += delta * 2.0
		_p_leg_l.rotation.x = move_toward(_p_leg_l.rotation.x, 0.0, 8.0 * delta)
		_p_leg_r.rotation.x = move_toward(_p_leg_r.rotation.x, 0.0, 8.0 * delta)
		_p_arm_l.rotation.x = move_toward(_p_arm_l.rotation.x, 0.0, 7.0 * delta)
		_p_arm_r.rotation.x = move_toward(_p_arm_r.rotation.x, 0.0, 7.0 * delta)
		_p_torso.rotation.x = lerp_angle(_p_torso.rotation.x, 0.0, 8.0 * delta)
		var squash := -0.08 * (_landing_timer / 0.22) if _landing_timer > 0.0 else 0.0
		_anim_root.position.y = -0.9 + sin(_anim_phase) * 0.012 + squash

func get_state_name() -> String:
	match current_state:
		PlayerState.IDLE:
			return "IDLE"
		PlayerState.WALK:
			return "WALK"
		PlayerState.RUN:
			return "RUN"
		PlayerState.JUMP:
			return "JUMP"
	return "UNKNOWN"

func trigger_jump() -> bool:
	if is_on_floor():
		velocity.y = jump_velocity
		return true
	return false

func set_scripted_movement(enabled: bool, move_vec: Vector2 = Vector2.ZERO, running: bool = false) -> void:
	_use_scripted_input = enabled
	_scripted_input = move_vec
	_scripted_run = running
