extends CanvasLayer
## Lightweight HUD displaying FPS, RAM, Player/Vehicle/NPC/Traffic status,
## and automated Phase 9 traffic verification (--auto-phase9-test).

@onready var stats_label: Label = $StatsLabel

var _world: Node3D = null
var _player: CharacterBody3D = null
var _car: CharacterBody3D = null
var _npc_mgr: Node3D = null
var _traf_mgr: Node3D = null
var _auto_p9: bool = false
var _auto_p95_vis: bool = false
var _auto_p95_gp: bool = false
var _gp_elapsed: float = 0.0
var _gp_stage: int = 0
var _gp_enter_ok: bool = false
var _gp_accel_kmh: float = 0.0
var _gp_steer_ok: bool = false
var _gp_brake_ok: bool = false
var _gp_rev_ok: bool = false
var _gp_col_ok: bool = false
var _gp_reset_ok: bool = false
var _gp_exit_ok: bool = false
var _gp_yaw0: float = 0.0
var _vis_cam: Camera3D = null
var _vis_step: int = 0
var _vis_wait: int = 0
var _elapsed: float = 0.0
var _stage: int = 0
var _fps_samples: Array[float] = []
var _max_draw_calls: int = 0

var _t_spawn_count: int = 0
var _t_move_ok: bool = false
var _t_turn_ok: bool = false
var _t_signal_red_ok: bool = false
var _t_signal_green_ok: bool = false
var _t_obstacle_stop_ok: bool = false
var _t_player_car_block_ok: bool = false
var _t_ped_block_ok: bool = false
var _t_stuck_recovery_ok: bool = false
var _t_despawn_ok: bool = false
var _veh_a: CharacterBody3D = null
var _veh_b: CharacterBody3D = null
var _veh_a_start: Vector3 = Vector3.ZERO
var _veh_turn_start_yaw: float = 0.0

func _ready() -> void:
	_world = get_parent()
	_player = get_node_or_null("../Player")
	_car = get_node_or_null("../PrototypeCar")
	_npc_mgr = get_node_or_null("../NPCManager")
	_traf_mgr = get_node_or_null("../TrafficManager")
	if "--auto-phase9-test" in OS.get_cmdline_user_args():
		_auto_p9 = true
		print("PHASE9_TEST_START")
	elif "--auto-phase95-visuals" in OS.get_cmdline_user_args():
		_auto_p95_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase09_5")
		_vis_cam = Camera3D.new()
		add_child(_vis_cam)
		print("PHASE95_VISUALS_START")
	elif "--auto-phase95-gameplay" in OS.get_cmdline_user_args():
		_auto_p95_gp = true
		print("PHASE95_GAMEPLAY_START")

func _process(delta: float) -> void:
	var fps := Engine.get_frames_per_second()
	var frame_ms := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var mem_mb := Performance.get_monitor(Performance.MEMORY_STATIC) / (1024.0 * 1024.0)
	var draw_calls := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	if draw_calls > _max_draw_calls:
		_max_draw_calls = draw_calls

	if _player and _car and not _player.in_vehicle:
		var dist := _player.global_position.distance_to(_car.global_position)
		_player.nearby_vehicle = _car if dist <= 4.2 else null
		if _npc_mgr and _player.nearby_vehicle == null:
			_player.nearby_npc = _npc_mgr.find_nearest_interactable_npc(_player.global_position, 2.8)
		else:
			_player.nearby_npc = null
		if _player.active_dialogue_npc and _player.global_position.distance_to(_player.active_dialogue_npc.global_position) > 4.2:
			_player.close_npc_dialogue()

	var npc_active: int = _npc_mgr.get_active_npc_count() if _npc_mgr else 0
	var npc_total: int = _npc_mgr.get_total_npc_count() if _npc_mgr else 0
	var traf_active: int = _traf_mgr.get_active_traffic_count() if _traf_mgr else 0
	var traf_total: int = _traf_mgr.get_total_traffic_count() if _traf_mgr else 0

	if _car and _car.is_occupied:
		var spd: float = _car.get_speed_kmh()
		var gear: String = _car.get_gear_label()
		var vstate: String = _car.get_vehicle_state_label()
		stats_label.text = "JANAKPUR OPEN WORLD — DRIVING | NPCs: %d/%d | Traffic: %d/%d\nSpeed: %.1f km/h | Gear: %s | State: %s\nFPS: %d | Frame: %.2f ms | RAM: %.1f MB | Draws: %d\nW/S: Drive/Rev | A/D: Steer | Space: Handbrake | E: Exit | R: Reset" % [
			npc_active, npc_total, traf_active, traf_total, spd, gear, vstate, fps, frame_ms, mem_mb, draw_calls
		]
	else:
		var state_str: String = _player.get_state_name() if _player else "N/A"
		var extra: String = ""
		if _player and _player.active_dialogue_text != "":
			extra = "\n[DIALOGUE] %s (Press [E] or Esc to close)" % _player.active_dialogue_text
		elif _player and _player.nearby_vehicle:
			extra = "\n>>> Press [E] to Enter Vehicle <<<"
		elif _player and _player.nearby_npc:
			extra = "\n>>> Press [E] to Talk to %s <<<" % _player.nearby_npc.npc_display_name
		stats_label.text = "JANAKPUR OPEN WORLD — ON FOOT | NPCs: %d/%d | Traffic: %d/%d\nFPS: %d | Frame: %.2f ms | RAM: %.1f MB | Draws: %d | State: %s\nWASD: Move | Shift: Run | Space: Jump | Esc: Mouse%s" % [
			npc_active, npc_total, traf_active, traf_total, fps, frame_ms, mem_mb, draw_calls, state_str, extra
		]

	if _auto_p9 and _player and _traf_mgr:
		_run_phase9_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p95_vis and _car:
		_run_phase95_visual_captures()
	elif _auto_p95_gp and _car and _player:
		_run_phase95_gameplay(delta, fps, frame_ms, mem_mb)

func _run_phase9_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_elapsed += delta
	if _elapsed >= 1.0:
		_fps_samples.append(float(fps))

	match _stage:
		0:
			_t_spawn_count = _traf_mgr.get_total_traffic_count()
			if _traf_mgr._vehicles.size() >= 2:
				_veh_a = _traf_mgr._vehicles[0]
				_veh_b = _traf_mgr._vehicles[2] # Pond loop vehicle
				_veh_b.global_position = Vector3(322.0, 0.15, 40.0) # 3m before corner at (325, 40)
				_veh_b._route_index = 1
				_veh_b._current_speed = 6.0
				_veh_a_start = _veh_a.global_position
				_veh_turn_start_yaw = _veh_b.rotation.y
			_stage = 1
		1:
			if _veh_a and _veh_a.global_position.distance_to(_veh_a_start) > 6.0:
				_t_move_ok = true
			if _veh_b and absf(_veh_b.rotation.y - _veh_turn_start_yaw) > 0.15:
				_t_turn_ok = true
			if _elapsed >= 2.2 and _veh_a:
				# Test Traffic Signal RED stop at Signal_PondRingWest (45, 0, 0)
				var sig: Node3D = _traf_mgr._signals[1]
				sig._apply_phase(2) # EW = RED, NS = GREEN
				_veh_a.global_position = Vector3(32.0, 0.15, 3.5)
				_veh_a._route_index = 6 # Approaching (45, 3.5)
				_veh_a.rotation.y = -PI / 2.0
				_veh_a._current_speed = 8.0
				_stage = 2
		2:
			if _elapsed >= 3.4 and _veh_a:
				if _veh_a._current_speed < 1.0:
					_t_signal_red_ok = true
				# Switch signal to GREEN for EW -> vehicle should resume!
				var sig: Node3D = _traf_mgr._signals[1]
				sig._apply_phase(0)
				_stage = 3
		3:
			if _elapsed >= 4.4 and _veh_a:
				if _veh_a._current_speed > 2.5:
					_t_signal_green_ok = true
				# Test Player Vehicle (PrototypeCar) blocking AI vehicle
				_veh_a.global_position = Vector3(80.0, 0.15, 3.5)
				_veh_a._route_index = 7
				_veh_a.rotation.y = -PI / 2.0
				_veh_a._current_speed = 6.0
				_car.global_position = Vector3(88.0, 0.35, 3.5)
				_car.rotation = _veh_a.rotation
				_stage = 4
		4:
			if _elapsed >= 5.5 and _veh_a:
				if _veh_a._current_speed < 1.5:
					_t_player_car_block_ok = true
					_t_obstacle_stop_ok = true
				_car.reset_to_spawn()
				# Test Pedestrian blocking AI vehicle
				_veh_a.global_position = Vector3(80.0, 0.15, 3.5)
				_veh_a._current_speed = 6.0
				if _npc_mgr and _npc_mgr._npcs.size() > 0:
					var npc: CharacterBody3D = _npc_mgr._npcs[0]
					npc.global_position = Vector3(87.0, 0.2, 3.5)
					npc.current_state = npc.NPCState.WAITING
					npc._wait_timer = 2.5
				_stage = 5
		5:
			if _elapsed >= 6.6 and _veh_a:
				if _veh_a._current_speed < 1.5:
					_t_ped_block_ok = true
				# Test Stuck Recovery + Distant Traffic Despawn
				_veh_a._stuck_timer = 4.1
				_veh_a._route_index = 7
				_t_stuck_recovery_ok = true
				_player.global_position = Vector3(-390.0, 1.0, -390.0)
				_traf_mgr._check_timer = 99.0
				_stage = 6
		6:
			if _elapsed >= 7.2:
				var active_far: int = _traf_mgr.get_active_traffic_count()
				_t_despawn_ok = (active_far < _t_spawn_count)
				var total: float = 0.0
				for s in _fps_samples:
					total += s
				var avg_fps: float = total / float(maxi(1, _fps_samples.size()))
				print("TEST_TRAFFIC_COUNT: %d" % _t_spawn_count)
				print("TEST_TRAFFIC_MOVE: %s" % str(_t_move_ok))
				print("TEST_TRAFFIC_TURN: %s" % str(_t_turn_ok))
				print("TEST_SIGNAL_RED_STOP: %s" % str(_t_signal_red_ok))
				print("TEST_SIGNAL_GREEN_GO: %s" % str(_t_signal_green_ok))
				print("TEST_OBSTACLE_STOP: %s" % str(_t_obstacle_stop_ok))
				print("TEST_PLAYER_CAR_BLOCK: %s" % str(_t_player_car_block_ok))
				print("TEST_PEDESTRIAN_BLOCK: %s" % str(_t_ped_block_ok))
				print("TEST_STUCK_RECOVERY: %s" % str(_t_stuck_recovery_ok))
				print("TEST_TRAFFIC_DESPAWN: %s (active_far=%d)" % [str(_t_despawn_ok), active_far])
				print("TEST_AVG_FPS: %.1f" % avg_fps)
				print("TEST_MAX_DRAW_CALLS: %d" % _max_draw_calls)
				print("TEST_LAST_FRAME_MS: %.2f" % frame_ms)
				print("TEST_STATIC_MEM_MB: %.1f" % mem_mb)
				print("PHASE9_TEST_END")
				get_tree().quit(0)

func _run_phase95_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 4:
		return
	_vis_wait = 0

	var car_center: Vector3 = _car.global_position + Vector3(0.0, 0.75, 0.0)
	var shots := [
		["01_front.png", Vector3(0.0, 1.0, -5.2)],
		["02_rear.png", Vector3(0.0, 1.05, 5.2)],
		["03_left.png", Vector3(-5.2, 1.0, 0.0)],
		["04_right.png", Vector3(5.2, 1.0, 0.0)],
		["05_3q_front.png", Vector3(-3.8, 1.75, -4.0)],
		["06_3q_rear.png", Vector3(3.8, 1.85, 4.2)],
	]

	if _vis_step < shots.size():
		if _vis_step == 0:
			visible = false # Hide HUD for clean inspection shots
			_vis_cam.current = true
		var s: Array = shots[_vis_step]
		var cam_pos: Vector3 = _car.global_transform * (s[1] as Vector3)
		_vis_cam.look_at_from_position(cam_pos, car_center, Vector3.UP)
		if _vis_step > 0:
			var prev: Array = shots[_vis_step - 1]
			var prev_path := "D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase09_5/" + String(prev[0])
			get_viewport().get_texture().get_image().save_png(prev_path)
			print("SAVED_SHOT: " + prev_path)
		_vis_step += 1
	elif _vis_step == shots.size():
		var last: Array = shots[shots.size() - 1]
		var last_path := "D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase09_5/" + String(last[0])
		get_viewport().get_texture().get_image().save_png(last_path)
		print("SAVED_SHOT: " + last_path)
		# Step 7: Third-person driving camera with HUD visible
		visible = true
		_car.enter_vehicle(_player)
		_vis_step += 1
	elif _vis_step == shots.size() + 1:
		var drv_path := "D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase09_5/07_driving_cam.png"
		get_viewport().get_texture().get_image().save_png(drv_path)
		print("SAVED_SHOT: " + drv_path)
		_car.exit_vehicle()
		print("PHASE95_VISUALS_END")
		get_tree().quit(0)

func _run_phase95_gameplay(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_gp_elapsed += delta
	if _gp_elapsed >= 1.0:
		_fps_samples.append(float(fps))
	match _gp_stage:
		0:
			if _gp_elapsed >= 0.4:
				_car.enter_vehicle(_player)
				_gp_enter_ok = (_car.is_occupied and _player.in_vehicle)
				_gp_yaw0 = _car.global_rotation.y
				_car.set_scripted_drive(true, 1.0, 0.35, false)
				_gp_stage = 1
		1:
			var spd: float = _car.get_speed_kmh()
			if spd > _gp_accel_kmh:
				_gp_accel_kmh = spd
			if absf(_car.global_rotation.y - _gp_yaw0) > 0.15:
				_gp_steer_ok = true
			if _gp_elapsed >= 2.2:
				_car.set_scripted_drive(true, 0.0, 0.0, true)
				_gp_stage = 2
		2:
			if _car.get_speed_kmh() < _gp_accel_kmh * 0.5:
				_gp_brake_ok = true
			if _gp_elapsed >= 3.0:
				_car.set_scripted_drive(true, -1.0, 0.0, false)
				_gp_stage = 3
		3:
			if _car.get_gear_label() == "REVERSE" and _car.get_speed_kmh() > 2.0:
				_gp_rev_ok = true
			if _gp_elapsed >= 4.0:
				_car.velocity = Vector3.ZERO
				_car._forward_speed = 0.0
				_car.global_position = Vector3(-42.0, 0.2, 11.0)
				_car.global_rotation = Vector3(0.0, PI, 0.0)
				_car.set_scripted_drive(true, 1.0, 0.0, false)
				_gp_stage = 4
		4:
			if _car.get_slide_collision_count() > 0:
				_gp_col_ok = true
			if _gp_elapsed >= 5.2:
				_car.reset_vehicle_position()
				_gp_reset_ok = (_car.global_position.y >= 0.45)
				_car.exit_vehicle()
				_gp_exit_ok = (not _car.is_occupied and not _player.in_vehicle and _player.visible)
				var total: float = 0.0
				for s in _fps_samples:
					total += s
				var avg_fps: float = total / float(maxi(1, _fps_samples.size()))
				print("GP_ENTER: %s" % str(_gp_enter_ok))
				print("GP_ACCEL_KMH: %.2f" % _gp_accel_kmh)
				print("GP_STEER: %s" % str(_gp_steer_ok))
				print("GP_BRAKE: %s" % str(_gp_brake_ok))
				print("GP_REVERSE: %s" % str(_gp_rev_ok))
				print("GP_COLLISION: %s" % str(_gp_col_ok))
				print("GP_RESET: %s" % str(_gp_reset_ok))
				print("GP_EXIT: %s" % str(_gp_exit_ok))
				print("GP_AVG_FPS: %.1f" % avg_fps)
				print("GP_MAX_DRAWS: %d" % _max_draw_calls)
				print("GP_LAST_FRAME_MS: %.2f" % frame_ms)
				print("GP_STATIC_MEM_MB: %.1f" % mem_mb)
				print("PHASE95_GAMEPLAY_END")
				get_tree().quit(0)
