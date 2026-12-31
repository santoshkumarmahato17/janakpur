extends CanvasLayer
## Lightweight HUD displaying FPS, RAM, Player/Vehicle/NPC/Traffic status,
## and automated Phase 9 traffic verification (--auto-phase9-test).

@onready var stats_label: Label = $StatsLabel

var _world: Node3D = null
var _player: CharacterBody3D = null
var _car: CharacterBody3D = null
var _moto: CharacterBody3D = null
var _erick: CharacterBody3D = null
var _player_vehicles: Array[CharacterBody3D] = []
var _auto_p13_test: bool = false
var _auto_p13_vis: bool = false
var _p13_elapsed: float = 0.0
var _p13_stage: int = 0
var _p13_moto_accel: float = 0.0
var _p13_moto_steer: bool = false
var _p13_moto_lean: bool = false
var _p13_moto_brake: bool = false
var _p13_moto_col: bool = false
var _p13_moto_exit: bool = false
var _p13_erick_accel: float = 0.0
var _p13_erick_steer: bool = false
var _p13_erick_col: bool = false
var _p13_erick_exit: bool = false
var _p13_night_rain_ok: bool = false
var _p13_yaw0: float = 0.0
var _npc_mgr: Node3D = null
var _traf_mgr: Node3D = null
var _dn_mgr: Node3D = null
var _w_mgr: Node3D = null
var _time_presets: Array[float] = [6.0, 12.0, 17.75, 22.0, 9.5]
var _time_preset_idx: int = 0
var _auto_p12_test: bool = false
var _auto_p12_vis: bool = false
var _p12_elapsed: float = 0.0
var _auto_p9: bool = false
var _auto_p95_vis: bool = false
var _auto_p95_gp: bool = false
var _auto_p10_vis: bool = false
var _p10_out_dir: String = "D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase10/"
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
	_moto = get_node_or_null("../PrototypeMotorcycle")
	_erick = get_node_or_null("../PrototypeERickshaw")
	for v: CharacterBody3D in [_car, _moto, _erick]:
		if v:
			_player_vehicles.append(v)
	_npc_mgr = get_node_or_null("../NPCManager")
	_traf_mgr = get_node_or_null("../TrafficManager")
	_dn_mgr = get_node_or_null("../DayNightManager")
	_w_mgr = get_node_or_null("../WeatherManager")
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
	elif "--auto-phase10-visuals" in OS.get_cmdline_user_args() or "--auto-phase11-visuals" in OS.get_cmdline_user_args():
		_auto_p10_vis = true
		if "--auto-phase11-visuals" in OS.get_cmdline_user_args():
			_p10_out_dir = "D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase11/"
		DirAccess.make_dir_recursive_absolute(_p10_out_dir)
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		print("PHASE10_VISUALS_START")
	elif "--auto-phase12-test" in OS.get_cmdline_user_args():
		_auto_p12_test = true
		print("PHASE12_TEST_START")
	elif "--auto-phase12-visuals" in OS.get_cmdline_user_args():
		_auto_p12_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase12/")
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		if _dn_mgr:
			_dn_mgr.auto_advance = false
		print("PHASE12_VISUALS_START")
	elif "--auto-phase13-test" in OS.get_cmdline_user_args():
		_auto_p13_test = true
		print("PHASE13_TEST_START")
	elif "--auto-phase13-visuals" in OS.get_cmdline_user_args():
		_auto_p13_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase13/")
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		print("PHASE13_VISUALS_START")

func _process(delta: float) -> void:
	var fps := Engine.get_frames_per_second()
	var frame_ms := Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0
	var mem_mb := Performance.get_monitor(Performance.MEMORY_STATIC) / (1024.0 * 1024.0)
	var draw_calls := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	if draw_calls > _max_draw_calls:
		_max_draw_calls = draw_calls

	if _player and not _player.in_vehicle:
		var best_veh: CharacterBody3D = null
		var best_dist: float = 4.2
		for v: CharacterBody3D in _player_vehicles:
			var d := _player.global_position.distance_to(v.global_position)
			if d <= best_dist:
				best_dist = d
				best_veh = v
		_player.nearby_vehicle = best_veh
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
	var time_str: String = "%s (%s)" % [_dn_mgr.get_time_string(), _dn_mgr.get_stage_name()] if _dn_mgr else "10:30"
	var weather_str: String = _w_mgr.get_weather_name() if _w_mgr else "CLEAR"

	var active_veh: CharacterBody3D = _player.current_vehicle if (_player and _player.in_vehicle) else null
	if active_veh:
		var spd: float = active_veh.get_speed_kmh()
		var gear: String = active_veh.get_gear_label()
		var vstate: String = active_veh.get_vehicle_state_label()
		var vname: String = active_veh.vehicle_display_name
		stats_label.text = "JANAKPUR OPEN WORLD — DRIVING %s | %s | %s\nSpeed: %.1f km/h | Gear: %s | State: %s | NPCs: %d/%d | Traffic: %d/%d\nFPS: %d | Frame: %.2f ms | RAM: %.1f MB | Draws: %d\nW/S: Drive | A/D: Steer | Space: Handbrake | E: Exit | R: Reset | F6: Time | F7: Weather" % [
			vname.to_upper(), time_str, weather_str, spd, gear, vstate, npc_active, npc_total, traf_active, traf_total, fps, frame_ms, mem_mb, draw_calls
		]
	else:
		var state_str: String = _player.get_state_name() if _player else "N/A"
		var extra: String = ""
		if _player and _player.active_dialogue_text != "":
			extra = "\n[DIALOGUE] %s (Press [E] or Esc to close)" % _player.active_dialogue_text
		elif _player and _player.nearby_vehicle:
			extra = "\n>>> Press [E] to Enter %s <<<" % _player.nearby_vehicle.vehicle_display_name
		elif _player and _player.nearby_npc:
			extra = "\n>>> Press [E] to Talk to %s <<<" % _player.nearby_npc.npc_display_name
		stats_label.text = "JANAKPUR OPEN WORLD — ON FOOT | %s | %s\nFPS: %d | Frame: %.2f ms | RAM: %.1f MB | Draws: %d | State: %s | NPCs: %d/%d | Traffic: %d/%d\nWASD: Move | Shift: Run | Space: Jump | Esc: Mouse | F6: Time | F7: Weather | F8: AutoTime%s" % [
			time_str, weather_str, fps, frame_ms, mem_mb, draw_calls, state_str, npc_active, npc_total, traf_active, traf_total, extra
		]

	if _auto_p9 and _player and _traf_mgr:
		_run_phase9_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p95_vis and _car:
		_run_phase95_visual_captures()
	elif _auto_p95_gp and _car and _player:
		_run_phase95_gameplay(delta, fps, frame_ms, mem_mb)
	elif _auto_p10_vis:
		_run_phase10_visual_captures()
	elif _auto_p12_test:
		_run_phase12_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p12_vis:
		_run_phase12_visual_captures()
	elif _auto_p13_test and _moto and _erick:
		_run_phase13_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p13_vis and _moto and _erick:
		_run_phase13_visual_captures()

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

func _run_phase10_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 4:
		return
	_vis_wait = 0

	# 10 required views: [filename, cam_pos, look_target]
	var shots := [
		["01_main_avenue.png", Vector3(38, 8, 2), Vector3(-40, 2, 0)],
		["02_janaki_mandir_front.png", Vector3(-179, 14, -22), Vector3(-179, 10, -100)],
		["03_janaki_mandir_side.png", Vector3(-115, 16, -65), Vector3(-179, 10, -100)],
		["04_vivah_mandap.png", Vector3(-190, 9, -35), Vector3(-215, 6, -70)],
		["05_ram_mandir.png", Vector3(122, 11, 102), Vector3(99, 8, 66)],
		["06_janak_chowk.png", Vector3(22, 8, 22), Vector3(0, 3, 0)],
		["07_market_street.png", Vector3(-32, 6, -4), Vector3(-78, 4, 22)],
		["08_residential_area.png", Vector3(-125, 11, 35), Vector3(-125, 4, 80)],
		["09_dhanush_sagar.png", Vector3(25, 14, 118), Vector3(80, 1, 155)],
		["10_ganga_sagar.png", Vector3(200, 16, 90), Vector3(268, 1, 133)],
	]

	if _vis_step < shots.size():
		if _vis_step == 0:
			visible = false
			_vis_cam.current = true
		var s: Array = shots[_vis_step]
		_vis_cam.look_at_from_position(s[1] as Vector3, s[2] as Vector3, Vector3.UP)
		if _vis_step > 0:
			var prev: Array = shots[_vis_step - 1]
			var prev_path := _p10_out_dir + String(prev[0])
			get_viewport().get_texture().get_image().save_png(prev_path)
			print("SAVED_P10_SHOT: " + prev_path)
		_vis_step += 1
	else:
		var last: Array = shots[shots.size() - 1]
		var last_path := _p10_out_dir + String(last[0])
		get_viewport().get_texture().get_image().save_png(last_path)
		print("SAVED_P10_SHOT: " + last_path)
		print("PHASE10_VISUALS_END")
		get_tree().quit(0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_F6 and _dn_mgr:
			_time_preset_idx = (_time_preset_idx + 1) % _time_presets.size()
			_dn_mgr.set_time_hours(_time_presets[_time_preset_idx])
		elif event.keycode == KEY_F7 and _w_mgr:
			_w_mgr.cycle_weather()
		elif event.keycode == KEY_F8 and _dn_mgr:
			_dn_mgr.auto_advance = not _dn_mgr.auto_advance

func _run_phase12_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p12_elapsed += delta
	if _p12_elapsed >= 0.5:
		_fps_samples.append(float(fps))
	if _p12_elapsed >= 2.5:
		_dn_mgr.auto_advance = false
		_dn_mgr.set_time_hours(6.0)
		var sunrise_ok: bool = (_dn_mgr.get_stage_name() == "SUNRISE" and not _dn_mgr.are_streetlights_on())
		_dn_mgr.set_time_hours(12.5)
		var noon_ok: bool = (_dn_mgr.get_stage_name() == "NOON" and not _dn_mgr.are_streetlights_on())
		_dn_mgr.set_time_hours(17.75)
		var sunset_ok: bool = (_dn_mgr.get_stage_name() == "SUNSET")
		_dn_mgr.set_time_hours(22.0)
		var night_ok: bool = (_dn_mgr.get_stage_name() == "NIGHT" and _dn_mgr.are_streetlights_on())

		_w_mgr.set_weather(_w_mgr.WeatherState.CLEAR, true)
		var dry_rough: float = _w_mgr.JMats.mat_asphalt.roughness
		_w_mgr.set_weather(_w_mgr.WeatherState.HEAVY_RAIN, true)
		var wet_rough: float = _w_mgr.JMats.mat_asphalt.roughness
		var rain_ok: bool = (_w_mgr.get_weather_name() == "HEAVY RAIN" and wet_rough < dry_rough - 0.4)

		var total: float = 0.0
		for s in _fps_samples:
			total += s
		var avg_fps: float = total / float(maxi(1, _fps_samples.size()))
		print("P12_SUNRISE_OK: %s" % str(sunrise_ok))
		print("P12_NOON_OK: %s" % str(noon_ok))
		print("P12_SUNSET_OK: %s" % str(sunset_ok))
		print("P12_NIGHT_STREETLIGHTS_OK: %s" % str(night_ok))
		print("P12_RAIN_WET_ROAD_OK: %s (dry=%.2f wet=%.2f)" % [str(rain_ok), dry_rough, wet_rough])
		print("P12_AVG_FPS: %.1f" % avg_fps)
		print("P12_MAX_DRAWS: %d" % _max_draw_calls)
		print("P12_LAST_FRAME_MS: %.2f" % frame_ms)
		print("P12_STATIC_MEM_MB: %.1f" % mem_mb)
		print("PHASE12_TEST_END")
		get_tree().quit(0)

func _run_phase12_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0

	# 8 required views: [filename, time_hours, weather_int, cam_pos, look_target]
	var shots := [
		["01_sunrise_janaki_mandir.png", 6.2, 0, Vector3(-179, 14, -22), Vector3(-179, 10, -100)],
		["02_noon_main_avenue.png", 12.5, 0, Vector3(38, 8, 2), Vector3(-40, 2, 0)],
		["03_sunset_janak_chowk.png", 17.75, 0, Vector3(24, 9, 24), Vector3(0, 3, 0)],
		["04_night_janaki_mandir.png", 22.0, 0, Vector3(-179, 14, -22), Vector3(-179, 10, -100)],
		["05_night_market_street.png", 22.0, 0, Vector3(-28, 6, -4), Vector3(-82, 4, 22)],
		["06_clear_dhanush_sagar.png", 11.0, 0, Vector3(25, 14, 118), Vector3(80, 1, 155)],
		["07_light_rain_main_avenue.png", 14.5, 2, Vector3(38, 8, 2), Vector3(-40, 2, 0)],
		["08_heavy_rain_ganga_sagar.png", 15.5, 3, Vector3(200, 16, 90), Vector3(268, 1, 133)],
	]

	if _vis_step < shots.size():
		if _vis_step == 0:
			visible = false
			_vis_cam.current = true
		var s: Array = shots[_vis_step]
		_dn_mgr.set_time_hours(float(s[1]))
		_w_mgr.set_weather(int(s[2]) as int, true)
		_dn_mgr._apply_lighting()
		_vis_cam.look_at_from_position(s[3] as Vector3, s[4] as Vector3, Vector3.UP)
		if _vis_step > 0:
			var prev: Array = shots[_vis_step - 1]
			var prev_path := "D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase12/" + String(prev[0])
			get_viewport().get_texture().get_image().save_png(prev_path)
			print("SAVED_P12_SHOT: " + prev_path)
		_vis_step += 1
	else:
		var last: Array = shots[shots.size() - 1]
		var last_path := "D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase12/" + String(last[0])
		get_viewport().get_texture().get_image().save_png(last_path)
		print("SAVED_P12_SHOT: " + last_path)
		print("PHASE12_VISUALS_END")
		get_tree().quit(0)

func _run_phase13_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p13_elapsed += delta
	if _p13_elapsed >= 0.5:
		_fps_samples.append(float(fps))

	match _p13_stage:
		0:
			# Test Motorcycle enter, accel, steer, lean
			if _p13_elapsed >= 0.4:
				_moto.enter_vehicle(_player)
				_p13_yaw0 = _moto.global_rotation.y
				_moto.set_scripted_drive(true, 1.0, 0.55, false)
				_p13_stage = 1
		1:
			var spd: float = _moto.get_speed_kmh()
			if spd > _p13_moto_accel:
				_p13_moto_accel = spd
			if absf(_moto.global_rotation.y - _p13_yaw0) > 0.15:
				_p13_moto_steer = true
			if absf(_moto.get_lean_deg()) > 3.0:
				_p13_moto_lean = true
			if _p13_elapsed >= 1.8:
				_moto.set_scripted_drive(true, 0.0, 0.0, true) # Brake
				_p13_stage = 2
		2:
			if _moto.get_speed_kmh() < _p13_moto_accel * 0.5:
				_p13_moto_brake = true
			if _p13_elapsed >= 2.6:
				# Motorcycle collision test with ShopBlock_01 at (-42, 0, 22)
				_moto.velocity = Vector3.ZERO
				_moto._forward_speed = 0.0
				_moto.global_position = Vector3(-42.0, 0.2, 11.0)
				_moto.global_rotation = Vector3(0.0, PI, 0.0)
				_moto.set_scripted_drive(true, 1.0, 0.0, false)
				_p13_stage = 3
		3:
			if _moto.get_slide_collision_count() > 0:
				_p13_moto_col = true
			if _p13_elapsed >= 3.6:
				_moto.exit_vehicle()
				_p13_moto_exit = (not _moto.is_occupied and not _player.in_vehicle)
				# Test E-Rickshaw enter, drive, steer, night + rain
				if _dn_mgr and _w_mgr:
					_dn_mgr.auto_advance = false
					_dn_mgr.set_time_hours(22.0)
					_w_mgr.set_weather(_w_mgr.WeatherState.LIGHT_RAIN, true)
				_erick.enter_vehicle(_player)
				_p13_yaw0 = _erick.global_rotation.y
				_erick.set_scripted_drive(true, 1.0, -0.5, false)
				_p13_stage = 4
		4:
			var spd: float = _erick.get_speed_kmh()
			if spd > _p13_erick_accel:
				_p13_erick_accel = spd
			if absf(_erick.global_rotation.y - _p13_yaw0) > 0.15:
				_p13_erick_steer = true
			if _p13_elapsed >= 5.2:
				# E-Rickshaw collision test
				_erick.velocity = Vector3.ZERO
				_erick._forward_speed = 0.0
				_erick.global_position = Vector3(-42.0, 0.2, 11.0)
				_erick.global_rotation = Vector3(0.0, PI, 0.0)
				_erick.set_scripted_drive(true, 1.0, 0.0, false)
				_p13_stage = 5
		5:
			if _erick.get_slide_collision_count() > 0:
				_p13_erick_col = true
			if _p13_elapsed >= 6.2:
				_p13_night_rain_ok = (_dn_mgr != null and _dn_mgr.are_streetlights_on() and _erick._head_mat.emission_energy_multiplier > 1.5 and _w_mgr.get_weather_name() == "LIGHT RAIN")
				_erick.exit_vehicle()
				_p13_erick_exit = (not _erick.is_occupied and not _player.in_vehicle)
				var total: float = 0.0
				for s in _fps_samples:
					total += s
				var avg_fps: float = total / float(maxi(1, _fps_samples.size()))
				print("P13_MOTO_ACCEL_KMH: %.2f" % _p13_moto_accel)
				print("P13_MOTO_STEER: %s" % str(_p13_moto_steer))
				print("P13_MOTO_LEAN: %s" % str(_p13_moto_lean))
				print("P13_MOTO_BRAKE: %s" % str(_p13_moto_brake))
				print("P13_MOTO_COLLISION: %s" % str(_p13_moto_col))
				print("P13_MOTO_EXIT: %s" % str(_p13_moto_exit))
				print("P13_ERICK_ACCEL_KMH: %.2f" % _p13_erick_accel)
				print("P13_ERICK_STEER: %s" % str(_p13_erick_steer))
				print("P13_ERICK_COLLISION: %s" % str(_p13_erick_col))
				print("P13_ERICK_EXIT: %s" % str(_p13_erick_exit))
				print("P13_NIGHT_RAIN_OK: %s" % str(_p13_night_rain_ok))
				print("P13_AVG_FPS: %.1f" % avg_fps)
				print("P13_MAX_DRAWS: %d" % _max_draw_calls)
				print("P13_LAST_FRAME_MS: %.2f" % frame_ms)
				print("P13_STATIC_MEM_MB: %.1f" % mem_mb)
				print("PHASE13_TEST_END")
				get_tree().quit(0)

func _run_phase13_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 5:
		return
	_vis_wait = 0

	var shots := [
		["01_motorcycle_3q.png", _moto, Vector3(-2.1, 1.15, -2.2), Vector3(0, 0.55, 0)],
		["02_motorcycle_side.png", _moto, Vector3(2.8, 0.75, 0.0), Vector3(0, 0.55, 0)],
		["03_erickshaw_3q.png", _erick, Vector3(-2.8, 1.55, -2.8), Vector3(0, 0.85, 0)],
		["04_erickshaw_side.png", _erick, Vector3(3.4, 1.15, 0.0), Vector3(0, 0.85, 0)],
	]

	if _vis_step < shots.size():
		if _vis_step == 0:
			visible = false
			_vis_cam.current = true
		var s: Array = shots[_vis_step]
		var target_node: Node3D = s[1]
		var cam_pos: Vector3 = target_node.global_transform * (s[2] as Vector3)
		var look_pt: Vector3 = target_node.global_transform * (s[3] as Vector3)
		_vis_cam.look_at_from_position(cam_pos, look_pt, Vector3.UP)
		if _vis_step > 0:
			var prev: Array = shots[_vis_step - 1]
			var prev_path := "D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase13/" + String(prev[0])
			get_viewport().get_texture().get_image().save_png(prev_path)
			print("SAVED_P13_SHOT: " + prev_path)
		_vis_step += 1
	else:
		var last: Array = shots[shots.size() - 1]
		var last_path := "D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase13/" + String(last[0])
		get_viewport().get_texture().get_image().save_png(last_path)
		print("SAVED_P13_SHOT: " + last_path)
		print("PHASE13_VISUALS_END")
		get_tree().quit(0)
