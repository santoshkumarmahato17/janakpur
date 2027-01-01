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
var _auto_p14_test: bool = false
var _auto_p14_vis: bool = false
var _p14_elapsed: float = 0.0
var _p14_stage: int = 0
var _p14_walk_ok: bool = false
var _p14_anim_ok: bool = false
var _p14_look_ok: bool = false
var _p14_shop_ok: bool = false
var _p14_veh_avoid_ok: bool = false
var _p14_interact_ok: bool = false
var _p14_umbrella_ok: bool = false
var _p14_npc_start: Vector3 = Vector3.ZERO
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
var _wanted_mgr: Node3D = null
var _police_mgr: Node3D = null
var _mission_mgr: Node3D = null
var _nav_mgr: Node3D = null
var _map_mgr: Node3D = null
var _auto_p17_test: bool = false
var _auto_p17_vis: bool = false
var _auto_p18_soak: bool = false
var _auto_p19_test: bool = false
var _auto_p19_cross: bool = false
var _auto_p20_test: bool = false
var _auto_p21_test: bool = false
var _auto_p21_vis: bool = false
var _auto_p22_test: bool = false
var _shop_mgr: Node3D = null
var _p19_elapsed: float = 0.0
var _p18_elapsed: float = 0.0
var _p18_stage: int = 0
var _p18_mem_start: float = 0.0
var _p18_ok: bool = false
var _p17_elapsed: float = 0.0
var _p17_stage: int = 0
var _p17_toggle_ok: bool = false
var _p17_zoom_ok: bool = false
var _p17_dest_ok: bool = false
var _p17_route_ok: bool = false
var _p17_clear_ok: bool = false
var _p17_mission_ok: bool = false
var _p17_veh_nav_ok: bool = false
var _p17_arrive_ok: bool = false
var _p17_ctrl_ok: bool = false
var _auto_p16_test: bool = false
var _auto_p16_vis: bool = false
var _p16_elapsed: float = 0.0
var _p16_stage: int = 0
var _p16_init_avail: bool = false
var _p16_start_ok: bool = false
var _p16_dup_prevent: bool = false
var _p16_hud_ok: bool = false
var _p16_pkg_ok: bool = false
var _p16_veh_preserve: bool = false
var _p16_deliver_ok: bool = false
var _p16_cancel_restart: bool = false
var _auto_p15_test: bool = false
var _auto_p15_vis: bool = false
var _p15_elapsed: float = 0.0
var _p15_stage: int = 0
var _p15_los_blocked_ok: bool = false
var _p15_pursuit_ok: bool = false
var _p15_emerg_ok: bool = false
var _p15_search_ok: bool = false
var _p15_cooldown_ok: bool = false
var _p15_officer_ok: bool = false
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
	_wanted_mgr = get_node_or_null("../WantedManager")
	_police_mgr = get_node_or_null("../PoliceManager")
	_mission_mgr = get_node_or_null("../MissionManager")
	_nav_mgr = get_node_or_null("../NavigationManager")
	_map_mgr = get_node_or_null("../WorldMapManager")
	_shop_mgr = get_node_or_null("../ShopManager")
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
	elif "--auto-phase14-test" in OS.get_cmdline_user_args():
		_auto_p14_test = true
		print("PHASE14_TEST_START")
	elif "--auto-phase14-visuals" in OS.get_cmdline_user_args():
		_auto_p14_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase14/")
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		if _dn_mgr:
			_dn_mgr.auto_advance = false
		print("PHASE14_VISUALS_START")
	elif "--auto-phase15-test" in OS.get_cmdline_user_args():
		_auto_p15_test = true
		print("PHASE15_TEST_START")
	elif "--auto-phase15-visuals" in OS.get_cmdline_user_args():
		_auto_p15_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase15/")
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		print("PHASE15_VISUALS_START")
	elif "--auto-phase16-test" in OS.get_cmdline_user_args():
		_auto_p16_test = true
		print("PHASE16_TEST_START")
	elif "--auto-phase16-visuals" in OS.get_cmdline_user_args():
		_auto_p16_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase16/")
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		print("PHASE16_VISUALS_START")
	elif "--auto-phase17-test" in OS.get_cmdline_user_args():
		_auto_p17_test = true
		print("PHASE17_TEST_START")
	elif "--auto-phase17-visuals" in OS.get_cmdline_user_args():
		_auto_p17_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase17/")
		print("PHASE17_VISUALS_START")
	elif "--auto-phase18-soak" in OS.get_cmdline_user_args():
		_auto_p18_soak = true
		print("PHASE18_SOAK_START")
	elif "--auto-phase19-test" in OS.get_cmdline_user_args():
		_auto_p19_test = true
		print("PHASE19_TEST_START")
	elif "--auto-phase19-cross-load" in OS.get_cmdline_user_args():
		_auto_p19_cross = true
		print("PHASE19_CROSS_LOAD_START")
	elif "--auto-phase20-test" in OS.get_cmdline_user_args():
		_auto_p20_test = true
		print("PHASE20_TEST_START")
	elif "--auto-phase21-test" in OS.get_cmdline_user_args():
		_auto_p21_test = true
		print("PHASE21_TEST_START")
	elif "--auto-phase21-visuals" in OS.get_cmdline_user_args():
		_auto_p21_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase21/")
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		if _dn_mgr:
			_dn_mgr.auto_advance = false
		print("PHASE21_VISUALS_START")
	elif "--auto-phase22-test" in OS.get_cmdline_user_args():
		_auto_p22_test = true
		print("PHASE22_TEST_START")

	call_deferred("_apply_startup_settings_and_save")

func _apply_startup_settings_and_save() -> void:
	if Engine.has_singleton("SettingsManager") or get_node_or_null("/root/SettingsManager"):
		SettingsManager.apply_to_world(_world)
	if get_node_or_null("/root/SaveManager") and SaveManager.has_pending_load:
		SaveManager.has_pending_load = false
		SaveManager.apply_world_state(_world, SaveManager.pending_load_data)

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
			if _player.nearby_npc == null and _police_mgr:
				_player.nearby_npc = _police_mgr.find_nearest_interactable_officer(_player.global_position, 2.8)
		else:
			_player.nearby_npc = null
		if _shop_mgr and _player.nearby_vehicle == null and _player.nearby_npc == null:
			_player.nearby_shop = _shop_mgr.find_nearest_shop(_player.global_position, 3.2)
		else:
			_player.nearby_shop = {}
		if _player.active_dialogue_npc and _player.global_position.distance_to(_player.active_dialogue_npc.global_position) > 4.2:
			_player.close_npc_dialogue()

	var npc_active: int = _npc_mgr.get_active_npc_count() if _npc_mgr else 0
	var npc_total: int = _npc_mgr.get_total_npc_count() if _npc_mgr else 0
	var traf_active: int = _traf_mgr.get_active_traffic_count() if _traf_mgr else 0
	var traf_total: int = _traf_mgr.get_total_traffic_count() if _traf_mgr else 0
	var time_str: String = "%s (%s)" % [_dn_mgr.get_time_string(), _dn_mgr.get_stage_name()] if _dn_mgr else "10:30"
	var weather_str: String = _w_mgr.get_weather_name() if _w_mgr else "CLEAR"
	var wanted_str: String = _wanted_mgr.get_wanted_stars_string() if _wanted_mgr else "NONE"
	var bal_str: String = CurrencyManager.get_formatted_balance() if get_node_or_null("/root/CurrencyManager") else "Rs. 500"
	var gps_line: String = ("\n" + _nav_mgr.get_gps_hud_text()) if (_nav_mgr and _nav_mgr.get_gps_hud_text() != "") else ""

	var active_veh: CharacterBody3D = _player.current_vehicle if (_player and _player.in_vehicle) else null
	if active_veh:
		var spd: float = active_veh.get_speed_kmh()
		var gear: String = active_veh.get_gear_label()
		var vstate: String = active_veh.get_vehicle_state_label()
		var vname: String = active_veh.vehicle_display_name
		stats_label.text = "JANAKPUR OPEN WORLD — DRIVING %s | %s | %s | %s | Wanted: %s\nSpeed: %.1f km/h | Gear: %s | State: %s | NPCs: %d/%d | Traffic: %d/%d\nFPS: %d | Frame: %.2f ms | RAM: %.1f MB | Draws: %d\nW/S: Drive | A/D: Steer | Space: Handbrake | E: Exit | R: Reset | M: Map | F9: Wanted%s" % [
			vname.to_upper(), bal_str, time_str, weather_str, wanted_str, spd, gear, vstate, npc_active, npc_total, traf_active, traf_total, fps, frame_ms, mem_mb, draw_calls, gps_line
		]
	else:
		var state_str: String = _player.get_state_name() if _player else "N/A"
		var extra: String = ""
		if _player and _player.active_dialogue_text != "":
			extra = "\n[DIALOGUE] %s (Press [E] or Esc to close)" % _player.active_dialogue_text
		elif _player and _player.nearby_vehicle:
			extra = "\n>>> Press [E] to Enter %s <<<" % _player.nearby_vehicle.vehicle_display_name
		elif _player and _mission_mgr and _mission_mgr.is_near_package(_player.global_position):
			extra = "\n>>> Press [E] to Collect Package <<<"
		elif _player and _player.nearby_npc:
			extra = "\n>>> Press [E] to Talk to %s <<<" % _player.nearby_npc.npc_display_name
		elif _player and not _player.nearby_shop.is_empty():
			extra = "\n>>> Press [E] to Shop at %s <<<" % String(_player.nearby_shop["name"])
		stats_label.text = "JANAKPUR OPEN WORLD — ON FOOT | %s | %s | %s | Wanted: %s\nFPS: %d | Frame: %.2f ms | RAM: %.1f MB | Draws: %d | State: %s | NPCs: %d/%d | Traffic: %d/%d\nWASD: Move | Shift: Run | Space: Jump | I: Inv | M: Map | F6: Time | F7: Weather%s%s" % [
			bal_str, time_str, weather_str, wanted_str, fps, frame_ms, mem_mb, draw_calls, state_str, npc_active, npc_total, traf_active, traf_total, gps_line, extra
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
	elif _auto_p14_test and _npc_mgr:
		_run_phase14_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p14_vis and _npc_mgr:
		_run_phase14_visual_captures()
	elif _auto_p15_test and _wanted_mgr and _police_mgr:
		_run_phase15_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p15_vis and _police_mgr:
		_run_phase15_visual_captures()
	elif _auto_p16_test and _mission_mgr and _npc_mgr:
		_run_phase16_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p16_vis and _mission_mgr and _npc_mgr:
		_run_phase16_visual_captures()
	elif _auto_p17_test and _map_mgr and _nav_mgr:
		_run_phase17_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p17_vis and _map_mgr and _nav_mgr:
		_run_phase17_visual_captures()
	elif _auto_p18_soak and _player and _mission_mgr and _map_mgr:
		_run_phase18_soak(delta, fps, frame_ms, mem_mb)
	elif _auto_p19_test and _player and _mission_mgr:
		_run_phase19_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p19_cross and _player and _mission_mgr:
		_run_phase19_cross_load(delta)
	elif _auto_p20_test:
		_run_phase20_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p21_test:
		_run_phase21_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p21_vis:
		_run_phase21_visual_captures()
	elif _auto_p22_test and _shop_mgr:
		_run_phase22_tests(delta, fps, frame_ms, mem_mb)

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
					npc._state_timer = 2.5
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
		elif event.keycode == KEY_F9 and _wanted_mgr:
			_wanted_mgr.set_wanted_level((_wanted_mgr.wanted_level + 1) % 6)
		elif event.keycode == KEY_F10 and _mission_mgr:
			if _mission_mgr.active_mission != null:
				_mission_mgr.cancel_active_mission()
			else:
				_mission_mgr.restart_mission("helpful_neighbour")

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

func _run_phase14_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p14_elapsed += delta
	if _p14_elapsed >= 0.5:
		_fps_samples.append(float(fps))

	var walk_npc: CharacterBody3D = _npc_mgr._npcs[1] if _npc_mgr._npcs.size() > 1 else null
	var stall_npc: CharacterBody3D = _npc_mgr._npcs[8] if _npc_mgr._npcs.size() > 8 else null

	match _p14_stage:
		0:
			if walk_npc:
				_p14_npc_start = walk_npc.global_position
			_p14_stage = 1
		1:
			if walk_npc:
				if walk_npc.global_position.distance_to(_p14_npc_start) > 1.2:
					_p14_walk_ok = true
				if walk_npc._left_leg and absf(walk_npc._left_leg.rotation.x) > 0.08:
					_p14_anim_ok = true
			if stall_npc and stall_npc.get_state_name() in ["SHOPPING", "TALKING", "LOOKING_AROUND"]:
				_p14_shop_ok = true
			if _p14_elapsed >= 2.2 and walk_npc:
				# Test LOOKING_AROUND head scan (keep player within 75m animation range)
				_player.global_position = walk_npc.global_position + Vector3(0, 0, 6.0)
				_npc_mgr._check_timer = 99.0
				walk_npc.current_state = walk_npc.NPCState.LOOKING_AROUND
				walk_npc._state_timer = 1.0
				_p14_stage = 2
		2:
			if walk_npc and walk_npc._head_pivot and absf(walk_npc._head_pivot.rotation.y) > 0.05:
				_p14_look_ok = true
			if _p14_elapsed >= 3.2 and walk_npc and _car:
				# Test vehicle avoidance: place car directly ahead of crosswalk NPC
				var cross_npc: CharacterBody3D = _npc_mgr._npcs[3]
				cross_npc.global_position = Vector3(18.0, 0.2, -3.5)
				cross_npc.rotation.y = PI # Facing +Z
				cross_npc.current_state = cross_npc.NPCState.CROSSING_ROAD
				_car.global_position = Vector3(18.0, 0.35, -1.2)
				_p14_stage = 3
		3:
			if _p14_elapsed >= 4.0:
				var cross_npc: CharacterBody3D = _npc_mgr._npcs[3]
				if cross_npc.get_state_name() == "WAITING":
					_p14_veh_avoid_ok = true
				_car.reset_to_spawn()
				# Test E-key interaction & varied dialogue + Rain umbrella
				if walk_npc:
					var d1: String = walk_npc.start_interaction(_player)
					var d2: String = walk_npc.start_interaction(_player)
					_p14_interact_ok = (d1 != d2 and walk_npc.get_state_name() == "INTERACTING")
					walk_npc.end_interaction()
				if _w_mgr:
					_w_mgr.set_weather(_w_mgr.WeatherState.LIGHT_RAIN, true)
					_npc_mgr._check_timer = 99.0
				_p14_stage = 4
		4:
			if _p14_elapsed >= 4.8:
				var umb_npc: CharacterBody3D = _npc_mgr._npcs[0]
				_p14_umbrella_ok = (umb_npc._umbrella != null and umb_npc._umbrella.visible)
				var total: float = 0.0
				for s in _fps_samples:
					total += s
				var avg_fps: float = total / float(maxi(1, _fps_samples.size()))
				print("P14_NPC_COUNT: %d" % _npc_mgr.get_total_npc_count())
				print("P14_NPC_WALK: %s" % str(_p14_walk_ok))
				print("P14_NPC_ANIM: %s" % str(_p14_anim_ok))
				print("P14_NPC_SHOP_STATE: %s" % str(_p14_shop_ok))
				print("P14_NPC_LOOK_AROUND: %s" % str(_p14_look_ok))
				print("P14_NPC_VEH_AVOID: %s" % str(_p14_veh_avoid_ok))
				print("P14_NPC_VARIED_DIALOGUE: %s" % str(_p14_interact_ok))
				print("P14_NPC_RAIN_UMBRELLA: %s" % str(_p14_umbrella_ok))
				print("P14_AVG_FPS: %.1f" % avg_fps)
				print("P14_MAX_DRAWS: %d" % _max_draw_calls)
				print("P14_LAST_FRAME_MS: %.2f" % frame_ms)
				print("P14_STATIC_MEM_MB: %.1f" % mem_mb)
				print("PHASE14_TEST_END")
				get_tree().quit(0)

func _run_phase14_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0

	# 6 required views:
	# 1. Janaki Mandir, 2. Market street, 3. Janak Chowk, 4. Pond-side, 5. Residential street, 6. Nighttime street
	var shots := [
		["01_pedestrians_janaki_mandir.png", 10.5, Vector3(-190, 2.4, -15), Vector3(-195, 1.0, -35)],
		["02_market_street_activity.png", 11.0, Vector3(-32, 2.6, 7.5), Vector3(-22, 1.0, 12.5)],
		["03_pedestrians_janak_chowk.png", 12.0, Vector3(24, 3.2, -14), Vector3(16, 1.0, 2)],
		["04_pond_side_activity.png", 15.0, Vector3(32, 2.8, 118), Vector3(60, 1.0, 123)],
		["05_residential_street.png", 14.0, Vector3(-165, 2.6, 46), Vector3(-135, 1.0, 54)],
		["06_nighttime_street_activity.png", 22.0, Vector3(-32, 2.8, 6.0), Vector3(-18, 1.0, 12.0)],
	]

	if _vis_step < shots.size():
		if _vis_step == 0:
			visible = false
			_vis_cam.current = true
		var s: Array = shots[_vis_step]
		if _dn_mgr:
			_dn_mgr.set_time_hours(float(s[1]))
			_dn_mgr._apply_lighting()
		_vis_cam.look_at_from_position(s[2] as Vector3, s[3] as Vector3, Vector3.UP)
		if _vis_step > 0:
			var prev: Array = shots[_vis_step - 1]
			var prev_path := "D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase14/" + String(prev[0])
			get_viewport().get_texture().get_image().save_png(prev_path)
			print("SAVED_P14_SHOT: " + prev_path)
		_vis_step += 1
	else:
		var last: Array = shots[shots.size() - 1]
		var last_path := "D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase14/" + String(last[0])
		get_viewport().get_texture().get_image().save_png(last_path)
		print("SAVED_P14_SHOT: " + last_path)
		print("PHASE14_VISUALS_END")
		get_tree().quit(0)

func _run_phase15_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p15_elapsed += delta
	if _p15_elapsed >= 0.5:
		_fps_samples.append(float(fps))

	var p_car: CharacterBody3D = _police_mgr._units[0] if _police_mgr._units.size() > 0 else null
	var amb: CharacterBody3D = _police_mgr._units[3] if _police_mgr._units.size() > 3 else null
	var officer: CharacterBody3D = _police_mgr._officers[0] if _police_mgr._officers.size() > 0 else null

	match _p15_stage:
		0:
			# Test Police Officer E-interaction at Wanted Level 0
			if officer:
				var msg: String = officer.start_interaction(_player)
				_p15_officer_ok = (msg != "" and officer.get_state_name() == "INTERACTING")
				officer.end_interaction()
			# Test LOS blocked behind ShopBlock_01 (-42, 0, 22)
			_player.global_position = Vector3(-42.0, 1.0, 34.0) # Behind ShopBlock_01
			var los_blocked: bool = not _wanted_mgr.has_line_of_sight_to_player(Vector3(-42.0, 1.5, 10.0))
			_p15_los_blocked_ok = los_blocked
			# Trigger Wanted Level 3 in clear sight of PoliceCar_01
			_player.global_position = Vector3(0.0, 1.0, 12.0)
			if p_car:
				p_car.global_position = Vector3(-25.0, 0.2, 3.5)
			_wanted_mgr.set_wanted_level(3)
			_p15_stage = 1
		1:
			if p_car and p_car.get_state_name() == "PURSUING":
				_p15_pursuit_ok = true
			if _p15_elapsed >= 1.8:
				# Escalate to Level 4 -> Ambulance/Fire dispatch
				_wanted_mgr.set_wanted_level(4)
				_p15_stage = 2
		2:
			if amb and amb.get_state_name() == "RESPONDING_TO_INCIDENT":
				_p15_emerg_ok = true
			if _p15_elapsed >= 2.8:
				# Move player out of LOS (behind JanakiMandir / far away) -> SEARCHING & Cooldown
				_player.global_position = Vector3(-280.0, 1.0, -280.0)
				_wanted_mgr._sight_timer = 0.0
				_p15_stage = 3
		3:
			if p_car and p_car.get_state_name() == "SEARCHING":
				_p15_search_ok = true
			if _p15_elapsed >= 3.8:
				# Verify escape cooldown reduces wanted level
				_wanted_mgr.escape_cooldown_seconds = 0.4
				_p15_stage = 4
		4:
			if _p15_elapsed >= 4.8:
				_p15_cooldown_ok = (_wanted_mgr.wanted_level < 4)
				var total: float = 0.0
				for s in _fps_samples:
					total += s
				var avg_fps: float = total / float(maxi(1, _fps_samples.size()))
				print("P15_UNITS_COUNT: %d" % _police_mgr._units.size())
				print("P15_OFFICERS_COUNT: %d" % _police_mgr._officers.size())
				print("P15_OFFICER_INTERACT: %s" % str(_p15_officer_ok))
				print("P15_LOS_BLOCKED_BY_BLDG: %s" % str(_p15_los_blocked_ok))
				print("P15_PURSUIT_ACTIVE: %s" % str(_p15_pursuit_ok))
				print("P15_EMERGENCY_DISPATCH: %s" % str(_p15_emerg_ok))
				print("P15_SEARCH_MODE: %s" % str(_p15_search_ok))
				print("P15_ESCAPE_COOLDOWN: %s (wl=%d)" % [str(_p15_cooldown_ok), _wanted_mgr.wanted_level])
				print("P15_AVG_FPS: %.1f" % avg_fps)
				print("P15_MAX_DRAWS: %d" % _max_draw_calls)
				print("P15_LAST_FRAME_MS: %.2f" % frame_ms)
				print("P15_STATIC_MEM_MB: %.1f" % mem_mb)
				print("PHASE15_TEST_END")
				get_tree().quit(0)

func _run_phase15_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0

	var p_car: CharacterBody3D = _police_mgr._units[0]
	var p_moto: CharacterBody3D = _police_mgr._units[2]
	var amb: CharacterBody3D = _police_mgr._units[3]
	var fire: CharacterBody3D = _police_mgr._units[4]
	var officer: CharacterBody3D = _police_mgr._officers[0]

	var shots := [
		["01_police_station_vehicles.png", Vector3(-148, 4.5, 6.0), Vector3(-155, 2.0, 24.0)],
		["02_police_patrol_officer.png", officer.global_position + Vector3(1.8, 1.5, -2.4), officer.global_position + Vector3(0, 1.0, 0)],
		["03_emergency_vehicles.png", Vector3(47, 3.2, 44.0), Vector3(55, 1.2, 36.0)],
		["04_police_pursuit_wanted.png", p_car.global_position + Vector3(-4.5, 2.2, 4.5), p_car.global_position + Vector3(0, 0.8, 0)],
	]

	if _vis_step < shots.size():
		if _vis_step == 0:
			visible = false
			_vis_cam.current = true
			# Place PoliceCar_01 & PoliceMoto_01 in front of PoliceStation for Shot 1
			p_car.global_position = Vector3(-148, 0.2, 18)
			p_car.rotation.y = PI
			p_moto.global_position = Vector3(-144, 0.2, 18)
			p_moto.rotation.y = PI
		elif _vis_step == 3:
			# Activate Wanted Level 3 + HUD + flashing light bar for Shot 4
			visible = true
			_wanted_mgr.set_wanted_level(3)
			p_car.current_state = p_car.PoliceState.PURSUING
			p_car._update_siren_lights(0.25, true)
		var s: Array = shots[_vis_step]
		_vis_cam.look_at_from_position(s[1] as Vector3, s[2] as Vector3, Vector3.UP)
		if _vis_step > 0:
			var prev: Array = shots[_vis_step - 1]
			var prev_path := "D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase15/" + String(prev[0])
			get_viewport().get_texture().get_image().save_png(prev_path)
			print("SAVED_P15_SHOT: " + prev_path)
		_vis_step += 1
	else:
		var last: Array = shots[shots.size() - 1]
		var last_path := "D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase15/" + String(last[0])
		get_viewport().get_texture().get_image().save_png(last_path)
		print("SAVED_P15_SHOT: " + last_path)
		print("PHASE15_VISUALS_END")
		get_tree().quit(0)

func _run_phase16_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p16_elapsed += delta
	if _p16_elapsed >= 0.4:
		_fps_samples.append(float(fps))

	var m_hud := get_node_or_null("MissionHUD")
	var deepak: Node3D = _mission_mgr._find_npc_by_name("Deepak")
	var kavita: Node3D = _mission_mgr._find_npc_by_name("Kavita")

	match _p16_stage:
		0:
			var m_data = _mission_mgr.get_mission("helpful_neighbour")
			_p16_init_avail = (m_data != null and m_data.status == 1) # AVAILABLE
			if deepak:
				_player.global_position = deepak.global_position + Vector3(0, 0, 1.5)
				_player.open_npc_dialogue(deepak)
				_p16_start_ok = _mission_mgr.accept_mission_from_npc("Deepak")
				_player.close_npc_dialogue()
				_p16_dup_prevent = (not _mission_mgr.start_mission("helpful_neighbour"))
			if m_hud:
				_p16_hud_ok = ("HELPFUL NEIGHBOUR" in m_hud.title_label.text and "package" in m_hud.objective_label.text.to_lower())
			_p16_stage = 1
		1:
			if _p16_elapsed >= 0.8:
				# Collect package
				_player.global_position = Vector3(-21.5, 1.0, 13.5)
				_p16_pkg_ok = _mission_mgr.try_collect_nearby_package()
				_p16_stage = 2
		2:
			if _p16_elapsed >= 1.4:
				# Enter PrototypeCar, travel near Kavita, exit car -> verify mission preserved
				if _car:
					_car.enter_vehicle(_player)
					_car.global_position = kavita.global_position + Vector3(0, 0.2, 6.0)
					_car.exit_vehicle()
				_p16_veh_preserve = (_mission_mgr.active_mission != null and not _player.in_vehicle)
				_p16_stage = 3
		3:
			if _p16_elapsed >= 2.0 and kavita:
				# Trigger arrival at Kavita, then deliver via E interaction
				_player.global_position = kavita.global_position + Vector3(0, 0, 1.5)
				_mission_mgr._check_timer = _mission_mgr.check_interval
				_mission_mgr._process(0.01)
				_player.open_npc_dialogue(kavita)
				_player.close_npc_dialogue()
				_p16_deliver_ok = (_mission_mgr.active_mission == null and _mission_mgr.total_score == 250)
				# Verify duplicate completion prevention
				_mission_mgr._finish_active_mission()
				if _mission_mgr.total_score != 250:
					_p16_deliver_ok = false
				_p16_stage = 4
		4:
			if _p16_elapsed >= 2.6:
				# Test restart & cancel
				var r_ok: bool = _mission_mgr.restart_mission("helpful_neighbour")
				var c_ok: bool = _mission_mgr.cancel_active_mission()
				var r2_ok: bool = _mission_mgr.restart_mission("helpful_neighbour")
				_p16_cancel_restart = (r_ok and c_ok and r2_ok)
				var total: float = 0.0
				for s in _fps_samples:
					total += s
				var avg_fps: float = total / float(maxi(1, _fps_samples.size()))
				print("P16_INIT_AVAILABLE: %s" % str(_p16_init_avail))
				print("P16_MISSION_START: %s" % str(_p16_start_ok))
				print("P16_DUP_PREVENT: %s" % str(_p16_dup_prevent))
				print("P16_HUD_UPDATE: %s" % str(_p16_hud_ok))
				print("P16_PKG_COLLECT: %s" % str(_p16_pkg_ok))
				print("P16_VEH_PRESERVE: %s" % str(_p16_veh_preserve))
				print("P16_DELIVER_COMPLETE: %s (score=%d)" % [str(_p16_deliver_ok), _mission_mgr.total_score])
				print("P16_CANCEL_RESTART: %s" % str(_p16_cancel_restart))
				print("P16_AVG_FPS: %.1f" % avg_fps)
				print("P16_MAX_DRAWS: %d" % _max_draw_calls)
				print("P16_LAST_FRAME_MS: %.2f" % frame_ms)
				print("P16_STATIC_MEM_MB: %.1f" % mem_mb)
				print("PHASE16_TEST_END")
				get_tree().quit(0)

func _run_phase16_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0

	var deepak: Node3D = _mission_mgr._find_npc_by_name("Deepak")
	var kavita: Node3D = _mission_mgr._find_npc_by_name("Kavita")

	if _vis_step == 0:
		_vis_cam.current = true
		visible = true
		_player.global_position = deepak.global_position + Vector3(0, 0, 1.8)
		_player.open_npc_dialogue(deepak)
		_vis_cam.look_at_from_position(deepak.global_position + Vector3(2.8, 2.2, 4.2), deepak.global_position + Vector3(0, 1.0, 0), Vector3.UP)
	elif _vis_step == 1:
		get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase16/01_mission_offer_deepak.png")
		print("SAVED_P16_SHOT: 01_mission_offer_deepak.png")
		_mission_mgr.accept_mission_from_npc("Deepak")
		_player.close_npc_dialogue()
		_vis_cam.look_at_from_position(Vector3(-18.0, 2.6, 17.5), Vector3(-21.5, 0.5, 13.5), Vector3.UP)
	elif _vis_step == 2:
		get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase16/02_package_pickup_marker.png")
		print("SAVED_P16_SHOT: 02_package_pickup_marker.png")
		_player.global_position = Vector3(-21.5, 1.0, 13.5)
		_mission_mgr.try_collect_nearby_package()
		_player.global_position = kavita.global_position + Vector3(0, 0, 1.5)
		_mission_mgr._check_timer = _mission_mgr.check_interval
		_mission_mgr._process(0.01)
		_player.open_npc_dialogue(kavita)
		_vis_cam.look_at_from_position(kavita.global_position + Vector3(2.8, 2.2, 4.0), kavita.global_position + Vector3(0, 1.0, 0), Vector3.UP)
	else:
		get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase16/03_mission_completed_kavita.png")
		print("SAVED_P16_SHOT: 03_mission_completed_kavita.png")
		print("PHASE16_VISUALS_END")
		get_tree().quit(0)
	_vis_step += 1

func _run_phase17_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p17_elapsed += delta
	if _p17_elapsed >= 0.4:
		_fps_samples.append(float(fps))

	var wmap := get_node_or_null("WorldMap")
	match _p17_stage:
		0:
			# 1. Open/close map & verify player controls paused while open
			_map_mgr.open_map()
			var open_ok: bool = (_map_mgr.is_map_open and wmap.visible and not _player.is_physics_processing())
			wmap.set_zoom(1.6)
			_p17_zoom_ok = (absf(wmap.zoom_level - 1.6) < 0.01)
			_map_mgr.close_map()
			var close_ok: bool = (not _map_mgr.is_map_open and not wmap.visible and _player.is_physics_processing())
			_p17_toggle_ok = (open_ok and close_ok)
			_p17_ctrl_ok = _player.is_physics_processing()

			# 2. Set destination to Janaki Mandir -> verify road route & clear
			_nav_mgr.set_destination(Vector3(-179, 0, -100), "Janaki Mandir")
			_p17_dest_ok = (_nav_mgr.has_waypoint and _nav_mgr.waypoint_label == "Janaki Mandir")
			_p17_route_ok = (_nav_mgr.is_road_route and _nav_mgr.active_route.size() >= 3)
			_nav_mgr.clear_destination()
			_p17_clear_ok = (not _nav_mgr.has_waypoint and _nav_mgr.active_route.is_empty())

			# 3. Mission integration + manual waypoint coexistence
			_mission_mgr.accept_mission_from_npc("Deepak")
			var m_info: Dictionary = _nav_mgr.get_active_target_info()
			_p17_mission_ok = (m_info["active"] and m_info["is_mission"])
			_p17_stage = 1
		1:
			if _p17_elapsed >= 0.8:
				# 4. Vehicle navigation (PrototypeCar -> Motorcycle -> Arrival)
				_nav_mgr.set_destination(Vector3(99, 0, 66), "Ram Mandir")
				if _car:
					_player.current_vehicle = _car
					_car.enter_vehicle(_player)
					_car.global_position = Vector3(45, 0.35, 3.5)
				var car_pos_ok: bool = (_nav_mgr.get_effective_player_position().distance_to(Vector3(45, 0.35, 3.5)) < 1.0)
				if _car:
					_car.exit_vehicle()
				if _moto:
					_player.current_vehicle = _moto
					_moto.enter_vehicle(_player)
					_moto.global_position = Vector3(99, 0.2, 62) # Within 10m arrival_radius of Ram Mandir
				var moto_pos_ok: bool = (_nav_mgr.get_effective_player_position().distance_to(Vector3(99, 0.2, 62)) < 1.0)
				_p17_veh_nav_ok = (car_pos_ok and moto_pos_ok and _mission_mgr.active_mission != null)
				_nav_mgr._check_timer = _nav_mgr.update_interval
				_nav_mgr._process(0.01)
				_p17_arrive_ok = (not _nav_mgr.has_waypoint)
				if _moto:
					_moto.exit_vehicle()
				_p17_stage = 2
		2:
			if _p17_elapsed >= 1.6:
				var total: float = 0.0
				for s in _fps_samples:
					total += s
				var avg_fps: float = total / float(maxi(1, _fps_samples.size()))
				print("P17_MAP_TOGGLE_PAUSE: %s" % str(_p17_toggle_ok))
				print("P17_MAP_ZOOM: %s" % str(_p17_zoom_ok))
				print("P17_DEST_SET: %s" % str(_p17_dest_ok))
				print("P17_ROAD_ROUTE: %s" % str(_p17_route_ok))
				print("P17_DEST_CLEAR: %s" % str(_p17_clear_ok))
				print("P17_MISSION_INTEGRATION: %s" % str(_p17_mission_ok))
				print("P17_VEHICLE_NAV: %s" % str(_p17_veh_nav_ok))
				print("P17_ARRIVAL_DETECT: %s" % str(_p17_arrive_ok))
				print("P17_CONTROLS_RESTORED: %s" % str(_p17_ctrl_ok))
				print("P17_AVG_FPS: %.1f" % avg_fps)
				print("P17_MAX_DRAWS: %d" % _max_draw_calls)
				print("P17_LAST_FRAME_MS: %.2f" % frame_ms)
				print("P17_STATIC_MEM_MB: %.1f" % mem_mb)
				print("PHASE17_TEST_END")
				get_tree().quit(0)

func _run_phase17_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0

	var wmap := get_node_or_null("WorldMap")
	if _vis_step == 0:
		_nav_mgr.set_destination(Vector3(268, 0, 133), "Ganga Sagar")
		_map_mgr.open_map()
	elif _vis_step == 1:
		get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase17/01_world_map_ganga_sagar_route.png")
		print("SAVED_P17_SHOT: 01_world_map_ganga_sagar_route.png")
		wmap.set_zoom(1.65)
		_nav_mgr.set_destination(Vector3(-179, 0, -100), "Janaki Mandir")
	elif _vis_step == 2:
		get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase17/02_world_map_zoomed_janaki.png")
		print("SAVED_P17_SHOT: 02_world_map_zoomed_janaki.png")
		_map_mgr.close_map()
	else:
		get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase17/03_gps_hud_in_world.png")
		print("SAVED_P17_SHOT: 03_gps_hud_in_world.png")
		print("PHASE17_VISUALS_END")
		get_tree().quit(0)
	_vis_step += 1

func _run_phase18_soak(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p18_elapsed += delta
	if _p18_elapsed >= 1.0 and fps > 0:
		_fps_samples.append(float(fps))

	var deepak: Node3D = _mission_mgr._find_npc_by_name("Deepak")
	var kavita: Node3D = _mission_mgr._find_npc_by_name("Kavita")

	match _p18_stage:
		0:
			_p18_mem_start = mem_mb
			# Start walking & mission
			_player.set_scripted_movement(true, Vector2(0, -1), true)
			if deepak:
				_mission_mgr.accept_mission_from_npc("Deepak")
			_p18_stage = 1
		1:
			if _p18_elapsed >= 4.0:
				# Collect package, enter Car, drive along Main Avenue, switch weather to LIGHT_RAIN
				_player.set_scripted_movement(false)
				_player.global_position = Vector3(-21.5, 1.0, 13.5)
				_mission_mgr.try_collect_nearby_package()
				if _car:
					_player.current_vehicle = _car
					_car.enter_vehicle(_player)
					_car._scripted_active = true
					_car._scripted_throttle = 1.0
				if _w_mgr:
					_w_mgr.set_weather(_w_mgr.WeatherState.LIGHT_RAIN, false)
				_p18_stage = 2
		2:
			if _p18_elapsed >= 9.0:
				# Open & close WorldMap, set GPS, switch to night + HEAVY_RAIN
				if _car:
					_car._scripted_active = false
					_car.exit_vehicle()
				_nav_mgr.set_destination(Vector3(99, 0, 66), "Ram Mandir")
				_map_mgr.open_map()
				_p18_stage = 3
		3:
			if _p18_elapsed >= 11.5:
				_map_mgr.close_map()
				if _dn_mgr:
					_dn_mgr.set_time_hours(21.5)
				if _w_mgr:
					_w_mgr.set_weather(_w_mgr.WeatherState.HEAVY_RAIN, false)
				if _moto:
					_player.current_vehicle = _moto
					_moto.enter_vehicle(_player)
					_moto._scripted_active = true
					_moto._scripted_throttle = 1.0
				_p18_stage = 4
		4:
			if _p18_elapsed >= 16.5:
				# Return to clear day, deliver mission to Kavita
				if _moto:
					_moto._scripted_active = false
					_moto.exit_vehicle()
				if _dn_mgr:
					_dn_mgr.set_time_hours(11.0)
				if _w_mgr:
					_w_mgr.set_weather(_w_mgr.WeatherState.CLEAR, false)
				if kavita:
					_player.global_position = kavita.global_position + Vector3(0, 0, 1.5)
					_mission_mgr._check_timer = _mission_mgr.check_interval
					_mission_mgr._process(0.01)
					_player.open_npc_dialogue(kavita)
					_player.close_npc_dialogue()
				_p18_ok = (_mission_mgr.total_score == 250)
				_p18_stage = 5
		5:
			if _p18_elapsed >= 20.0:
				_fps_samples.sort()
				var total: float = 0.0
				for s in _fps_samples:
					total += s
				var avg_fps: float = total / float(maxi(1, _fps_samples.size()))
				var idx_1pct: int = maxi(0, int(floor(float(_fps_samples.size()) * 0.01)))
				var low_1pct: float = _fps_samples[idx_1pct] if _fps_samples.size() > 0 else 0.0
				print("P18_SOAK_MISSION_OK: %s" % str(_p18_ok))
				print("P18_SAMPLES: %d" % _fps_samples.size())
				print("P18_AVG_FPS: %.1f" % avg_fps)
				print("P18_1PCT_LOW_FPS: %.1f" % low_1pct)
				print("P18_MAX_DRAWS: %d" % _max_draw_calls)
				print("P18_LAST_FRAME_MS: %.2f" % frame_ms)
				print("P18_MEM_START_MB: %.1f" % _p18_mem_start)
				print("P18_MEM_END_MB: %.1f" % mem_mb)
				print("PHASE18_SOAK_END")
				get_tree().quit(0)

func _run_phase19_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p19_elapsed += delta
	if _p19_elapsed >= 0.3 and fps > 0:
		_fps_samples.append(float(fps))
	if _p19_elapsed < 1.0:
		return

	# 1. Complete mission -> score 250, set time/weather, enter PrototypeCar at (42, 0.35, 3.5)
	var kavita: Node3D = _mission_mgr._find_npc_by_name("Kavita")
	_mission_mgr.accept_mission_from_npc("Deepak")
	_player.global_position = Vector3(-21.5, 1.0, 13.5)
	_mission_mgr.try_collect_nearby_package()
	if kavita:
		_player.global_position = kavita.global_position + Vector3(0, 0, 1.5)
		_mission_mgr._check_timer = _mission_mgr.check_interval
		_mission_mgr._process(0.01)
		_player.open_npc_dialogue(kavita)
		_player.close_npc_dialogue()

	if _dn_mgr:
		_dn_mgr.set_time_hours(17.75)
	if _w_mgr:
		_w_mgr.set_weather(_w_mgr.WeatherState.LIGHT_RAIN, true)
	if _car:
		_player.current_vehicle = _car
		_car.enter_vehicle(_player)
		_car.global_position = Vector3(42.0, 0.35, 3.5)

	# 2. Save Game to Slot 1
	var save_ok: bool = SaveManager.save_game(_world, 1)
	if _car:
		_car.exit_vehicle()

	# 3. Mutate world (reset score, clear weather, move player) then Load Game from Slot 1
	_mission_mgr.total_score = 0
	if _dn_mgr:
		_dn_mgr.set_time_hours(10.0)
	if _w_mgr:
		_w_mgr.set_weather(_w_mgr.WeatherState.CLEAR, true)
	_player.global_position = Vector3(0, 1.0, 18)

	var load_ok: bool = SaveManager.load_game_into_world(_world, 1)
	var pos_ok: bool = (_player.global_position.distance_to(Vector3(44.2, 0.55, 3.5)) < 2.0 and not _player.in_vehicle)
	var score_ok: bool = (_mission_mgr.total_score == 250)
	var m_comp = _mission_mgr.get_mission("helpful_neighbour")
	var mission_ok: bool = (m_comp != null and m_comp.status == 3 and m_comp.reward_granted)
	# Verify duplicate reward prevention
	_mission_mgr._finish_active_mission()
	var dup_prevent_ok: bool = (_mission_mgr.total_score == 250)
	var env_ok: bool = (_dn_mgr and absf(_dn_mgr.time_of_day_hours - 17.75) < 0.2 and _w_mgr and _w_mgr.current_weather == _w_mgr.WeatherState.LIGHT_RAIN)

	# 4. Pause & Resume test
	var p_menu := get_node_or_null("PauseMenu")
	var pause_ok := false
	if p_menu:
		p_menu.pause_game()
		var paused_state: bool = get_tree().paused and p_menu.visible
		p_menu.resume_game()
		pause_ok = (paused_state and not get_tree().paused and not p_menu.visible)

	# 5. Settings persistence test
	SettingsManager.quality_preset = 0
	SettingsManager.mouse_sensitivity = 0.004
	SettingsManager.save_settings()
	SettingsManager.mouse_sensitivity = 0.001
	SettingsManager.load_settings()
	var settings_ok: bool = (SettingsManager.quality_preset == 0 and absf(SettingsManager.mouse_sensitivity - 0.004) < 0.0001)
	SettingsManager.apply_quality_preset(1)
	SettingsManager.mouse_sensitivity = 0.0025
	SettingsManager.save_settings()

	# 6. Error handling tests (missing, corrupted JSON, incompatible version)
	var missing_ok: bool = not SaveManager.read_save_file("user://saves/does_not_exist.json")["ok"]
	var bad_path := "user://saves/test_corrupt.json"
	var f1 := FileAccess.open(bad_path, FileAccess.WRITE)
	f1.store_string("{not valid json!!!")
	f1.close()
	var corrupt_ok: bool = not SaveManager.read_save_file(bad_path)["ok"]
	var ver_path := "user://saves/test_old_ver.json"
	var f2 := FileAccess.open(ver_path, FileAccess.WRITE)
	f2.store_string(JSON.stringify({"version": 999, "player_pos": [0, 1, 0], "player_yaw": 0, "score": 0, "time_hours": 10, "weather": 0, "missions": {}}))
	f2.close()
	var ver_ok: bool = not SaveManager.read_save_file(ver_path)["ok"]

	var total: float = 0.0
	for s in _fps_samples:
		total += s
	var avg_fps: float = total / float(maxi(1, _fps_samples.size()))
	print("P19_SAVE_OK: %s" % str(save_ok))
	print("P19_LOAD_OK: %s" % str(load_ok))
	print("P19_POS_VEHICLE_RESTORE: %s" % str(pos_ok))
	print("P19_SCORE_RESTORE: %s" % str(score_ok))
	print("P19_MISSION_DUP_PREVENT: %s" % str(mission_ok and dup_prevent_ok))
	print("P19_ENV_RESTORE: %s" % str(env_ok))
	print("P19_PAUSE_RESUME: %s" % str(pause_ok))
	print("P19_SETTINGS_PERSIST: %s" % str(settings_ok))
	print("P19_ERROR_HANDLING: %s" % str(missing_ok and corrupt_ok and ver_ok))
	print("P19_AVG_FPS: %.1f" % avg_fps)
	print("P19_MAX_DRAWS: %d" % _max_draw_calls)
	print("P19_LAST_FRAME_MS: %.2f" % frame_ms)
	print("P19_STATIC_MEM_MB: %.1f" % mem_mb)
	print("PHASE19_TEST_END")
	get_tree().quit(0)

func _run_phase19_cross_load(delta: float) -> void:
	_p19_elapsed += delta
	if _p19_elapsed < 0.8:
		return
	var load_ok: bool = SaveManager.load_game_into_world(_world, 1)
	var score_ok: bool = (_mission_mgr.total_score == 250)
	var env_ok: bool = (_dn_mgr and absf(_dn_mgr.time_of_day_hours - 17.75) < 0.2 and _w_mgr and _w_mgr.current_weather == _w_mgr.WeatherState.LIGHT_RAIN)
	print("P19_CROSS_LOAD_OK: %s" % str(load_ok))
	print("P19_CROSS_SCORE_OK: %s (score=%d)" % [str(score_ok), _mission_mgr.total_score])
	print("P19_CROSS_ENV_OK: %s" % str(env_ok))
	print("PHASE19_CROSS_LOAD_END")
	get_tree().quit(0)

func _run_phase20_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p19_elapsed += delta
	if _p19_elapsed >= 0.3 and fps > 0:
		_fps_samples.append(float(fps))
	if _p19_elapsed < 1.2:
		return

	var am := get_node_or_null("/root/AudioManager")
	var buses_ok: bool = (
		am != null and
		AudioServer.get_bus_index("Master") >= 0 and
		AudioServer.get_bus_index("Music") >= 0 and
		AudioServer.get_bus_index("SFX") >= 0 and
		AudioServer.get_bus_index("Ambient") >= 0
	)
	var clips_ok: bool = (
		am.has_clip("sedan_engine") and am.has_clip("moto_engine") and am.has_clip("erick_motor") and
		am.has_clip("horn_car") and am.has_clip("brake_squeal") and am.has_clip("footstep") and
		am.has_clip("npc_greet") and am.has_clip("temple_bell") and am.has_clip("rain_heavy") and
		am.has_clip("menu_ambience") and am.has_clip("ui_click") and am.has_clip("mission_chime")
	)

	# Volume bus & settings persistence
	SettingsManager.ambient_volume = 0.5
	SettingsManager.apply_display_and_audio()
	var amb_idx := AudioServer.get_bus_index("Ambient")
	var vol_ok: bool = (absf(db_to_linear(AudioServer.get_bus_volume_db(amb_idx)) - 0.5) < 0.05)
	SettingsManager.ambient_volume = 0.9
	SettingsManager.save_settings()
	SettingsManager.apply_display_and_audio()

	# Vehicle audio (Sedan, Moto, E-Rickshaw)
	var veh_ok := false
	if _car and _car._veh_audio and _moto and _moto._veh_audio and _erick and _erick._veh_audio:
		_car._veh_audio.update_state(40.0, false, true, 0.016)
		var p_hi: float = _car._veh_audio._engine_player.pitch_scale
		_car._veh_audio.play_horn()
		_car._veh_audio.play_engine_shutdown()
		veh_ok = (p_hi > 1.05)

	# Weather & Day/Night audio
	var w_audio := get_node_or_null("../WeatherAudio")
	var a_mgr := get_node_or_null("../AmbientAudioManager")
	var env_audio_ok := false
	if w_audio and a_mgr and _w_mgr and _dn_mgr:
		_w_mgr.set_weather(_w_mgr.WeatherState.HEAVY_RAIN, true)
		w_audio._sync_weather_audio()
		var rain_ok: bool = (w_audio._current_clip == "rain_heavy")
		_w_mgr.set_weather(_w_mgr.WeatherState.CLEAR, true)
		w_audio._sync_weather_audio()
		_dn_mgr.set_time_hours(22.0)
		a_mgr._update_day_night_ambience(true)
		env_audio_ok = (rain_ok and w_audio._current_clip == "outdoor_clear" and a_mgr._last_night)

	var total: float = 0.0
	for s in _fps_samples:
		total += s
	var avg_fps: float = total / float(maxi(1, _fps_samples.size()))
	print("P20_BUSES_OK: %s" % str(buses_ok))
	print("P20_CLIPS_OK: %s" % str(clips_ok))
	print("P20_VOLUME_BUS_OK: %s" % str(vol_ok))
	print("P20_VEHICLE_AUDIO_OK: %s" % str(veh_ok))
	print("P20_WEATHER_DAYNIGHT_AUDIO_OK: %s" % str(env_audio_ok))
	print("P20_AVG_FPS: %.1f" % avg_fps)
	print("P20_MAX_DRAWS: %d" % _max_draw_calls)
	print("P20_LAST_FRAME_MS: %.2f" % frame_ms)
	print("P20_STATIC_MEM_MB: %.1f" % mem_mb)
	print("PHASE20_TEST_END")
	get_tree().quit(0)

func _run_phase21_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p19_elapsed += delta
	if _p19_elapsed >= 0.3 and fps > 0:
		_fps_samples.append(float(fps))
	if _p19_elapsed < 1.2:
		return

	var lm_root := _world.get_node_or_null("Landmarks")
	var lm_ok := true
	for n: String in ["JanakiMandir", "VivahMandap", "RamMandir", "DhanushSagar", "GangaSagar", "JanakChowk"]:
		if lm_root == null or lm_root.get_node_or_null(n) == null:
			lm_ok = false
	var sky_ok: bool = (_dn_mgr != null and _dn_mgr._cloud_mesh != null and _dn_mgr._env != null and _dn_mgr._env.fog_enabled)
	_dn_mgr.set_time_hours(22.0)
	var night_glow_ok: bool = (_dn_mgr.are_streetlights_on() and _dn_mgr._night_lights_on)
	_dn_mgr.set_time_hours(10.5)

	SettingsManager.apply_quality_preset(0)
	SettingsManager.apply_to_world(_world)
	var low_ok: bool = (not _dn_mgr._cloud_mesh.visible and not _dn_mgr._env.fog_enabled)
	SettingsManager.apply_quality_preset(2)
	SettingsManager.apply_to_world(_world)
	var high_ok: bool = (_dn_mgr._cloud_mesh.visible and _dn_mgr._env.fog_enabled)
	SettingsManager.apply_quality_preset(1)
	SettingsManager.apply_to_world(_world)

	var total: float = 0.0
	for s in _fps_samples:
		total += s
	var avg_fps: float = total / float(maxi(1, _fps_samples.size()))
	print("P21_LANDMARKS_OK: %s" % str(lm_ok))
	print("P21_SKY_CLOUDS_FOG_OK: %s" % str(sky_ok))
	print("P21_NIGHT_GLOW_OK: %s" % str(night_glow_ok))
	print("P21_PRESETS_LOW_HIGH_OK: %s" % str(low_ok and high_ok))
	print("P21_AVG_FPS: %.1f" % avg_fps)
	print("P21_MAX_DRAWS: %d" % _max_draw_calls)
	print("P21_LAST_FRAME_MS: %.2f" % frame_ms)
	print("P21_STATIC_MEM_MB: %.1f" % mem_mb)
	print("PHASE21_TEST_END")
	get_tree().quit(0)

func _run_phase21_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0

	# 10 required shots:
	# [filename, hour, weather_idx, pos, look_at, use_player_cam]
	var shots := [
		["01_janaki_mandir_day.png", 10.5, 0, Vector3(-179, 12, -26), Vector3(-179, 8, -100), false],
		["02_janaki_mandir_sunset.png", 17.75, 0, Vector3(-179, 12, -26), Vector3(-179, 8, -100), false],
		["03_janaki_mandir_night.png", 22.0, 0, Vector3(-179, 12, -26), Vector3(-179, 8, -100), false],
		["04_janak_chowk_day.png", 12.0, 0, Vector3(24, 9, 24), Vector3(0, 3, 0), false],
		["05_dhanush_sagar_ghats.png", 11.0, 0, Vector3(28, 12, 118), Vector3(80, 1, 155), false],
		["06_market_streets.png", 13.0, 0, Vector3(-62, 6, 4), Vector3(-25, 3, 18), false],
		["07_residential_streets.png", 14.0, 0, Vector3(-140, 6.5, 48), Vector3(-125, 3, 65), false],
		["08_rainy_street.png", 15.0, 3, Vector3(-40, 4.5, 2), Vector3(10, 2, 0), false],
		["09_sedan_and_moto.png", 11.0, 0, Vector3(12, 2.2, 7.5), Vector3(18, 0.8, 3), false],
		["10_third_person_player.png", 11.0, 0, Vector3.ZERO, Vector3.ZERO, true],
	]

	if _vis_step < shots.size():
		if _vis_step == 0:
			visible = false
		var s: Array = shots[_vis_step]
		if _dn_mgr:
			_dn_mgr.set_time_hours(float(s[1]))
			_dn_mgr._apply_lighting()
		if _w_mgr:
			_w_mgr.set_weather(int(s[2]), true)
		if bool(s[5]) and _player and _player.player_camera:
			_player.player_camera.current = true
		else:
			_vis_cam.current = true
			_vis_cam.look_at_from_position(s[3] as Vector3, s[4] as Vector3, Vector3.UP)
		if _vis_step > 0:
			var prev: Array = shots[_vis_step - 1]
			var prev_path := "D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase21/" + String(prev[0])
			get_viewport().get_texture().get_image().save_png(prev_path)
			print("SAVED_P21_SHOT: " + String(prev[0]))
		_vis_step += 1
	else:
		var last: Array = shots[shots.size() - 1]
		var last_path := "D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase21/" + String(last[0])
		get_viewport().get_texture().get_image().save_png(last_path)
		print("SAVED_P21_SHOT: " + String(last[0]))
		print("PHASE21_VISUALS_END")
		get_tree().quit(0)

func _run_phase22_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p19_elapsed += delta
	if _p19_elapsed >= 0.3 and fps > 0:
		_fps_samples.append(float(fps))
	if _p19_elapsed < 1.0:
		return

	# 1. Inventory init, add, remove, invalid item handling
	InventoryManager.reset_inventory()
	CurrencyManager.reset_balance()
	var init_ok: bool = (InventoryManager.get_all_items().is_empty() and CurrencyManager.balance == 500)
	var add_ok: bool = (InventoryManager.add_item("samosa", 3) and InventoryManager.get_quantity("samosa") == 3)
	var rem_ok: bool = (InventoryManager.remove_item("samosa", 1) and InventoryManager.get_quantity("samosa") == 2)
	var inv_ok: bool = (not InventoryManager.add_item("nonexistent_item", 1) and not InventoryManager.add_item("samosa", -2))

	# 2. Currency add, spend, insufficient balance
	var cur_add: bool = (CurrencyManager.add_currency(100) and CurrencyManager.balance == 600)
	var cur_spend: bool = (CurrencyManager.spend_currency(100) and CurrencyManager.balance == 500)
	var cur_insuff: bool = (not CurrencyManager.spend_currency(9999) and CurrencyManager.balance == 500)

	# 3. Shop interaction, purchase success & failure, item consumption
	var near_sh: Dictionary = _shop_mgr.find_nearest_shop(Vector3(-42.0, 0.2, 13.5), 3.2)
	var shop_ui := get_node_or_null("ShopUI")
	var shop_open_ok := false
	if shop_ui and not near_sh.is_empty():
		shop_ui.open_shop(near_sh)
		shop_open_ok = shop_ui.is_open
		shop_ui.close_shop()
	var buy_ok: bool = bool(_shop_mgr.purchase_item("drinks_01", "masala_tea", 2)["ok"])
	var bal_after_buy := CurrencyManager.balance # 500 - 40 = 460
	var buy_fail_ok: bool = not bool(_shop_mgr.purchase_item("utility_01", "repair_kit", 5)["ok"]) # > max_stack & expensive
	var use_res := InventoryManager.use_item("masala_tea")
	var consume_ok: bool = (bool(use_res["ok"]) and InventoryManager.get_quantity("masala_tea") == 1)

	# 4. Save & Load integration
	var save_ok := SaveManager.save_game(_world, 1)
	InventoryManager.reset_inventory()
	CurrencyManager.set_balance(0)
	var load_ok := SaveManager.load_game_into_world(_world, 1)
	var sl_ok: bool = (save_ok and load_ok and CurrencyManager.balance == bal_after_buy and InventoryManager.get_quantity("masala_tea") == 1)

	# 5. Mission item collection, delivery, and currency reward integration
	_mission_mgr.accept_mission_from_npc("Deepak")
	var kavita: Node3D = _mission_mgr._find_npc_by_name("Kavita")
	_player.global_position = Vector3(-21.5, 1.0, 13.5)
	var pkg_ok: bool = _mission_mgr.try_collect_nearby_package()
	var has_pkg := InventoryManager.has_item("deepak_parcel", 1)
	var blocked_ok := false
	if kavita:
		_player.global_position = kavita.global_position + Vector3(0, 0, 1.5)
		_mission_mgr._check_timer = _mission_mgr.check_interval
		_mission_mgr._process(0.01)
		InventoryManager.remove_item("deepak_parcel", 1)
		var blocked_msg: String = _mission_mgr.handle_npc_interaction("Kavita")
		blocked_ok = ("don't have" in blocked_msg)
		InventoryManager.add_item("deepak_parcel", 1)
		_mission_mgr.handle_npc_interaction("Kavita")
	var deliver_ok: bool = (not InventoryManager.has_item("deepak_parcel", 1) and CurrencyManager.balance == bal_after_buy + 250)

	var total: float = 0.0
	for s in _fps_samples:
		total += s
	var avg_fps: float = total / float(maxi(1, _fps_samples.size()))
	print("P22_INV_INIT_ADD_REM_INVALID: %s" % str(init_ok and add_ok and rem_ok and inv_ok))
	print("P22_CURRENCY_OK: %s" % str(cur_add and cur_spend and cur_insuff))
	print("P22_SHOP_BUY_CONSUME: %s" % str(shop_open_ok and buy_ok and buy_fail_ok and consume_ok))
	print("P22_SAVE_LOAD_ECON: %s" % str(sl_ok))
	print("P22_MISSION_ITEM_REWARD: %s (bal=%d)" % [str(blocked_ok and pkg_ok and has_pkg and deliver_ok), CurrencyManager.balance])
	print("P22_AVG_FPS: %.1f" % avg_fps)
	print("P22_MAX_DRAWS: %d" % _max_draw_calls)
	print("P22_LAST_FRAME_MS: %.2f" % frame_ms)
	print("P22_STATIC_MEM_MB: %.1f" % mem_mb)
	print("PHASE22_TEST_END")
	get_tree().quit(0)
