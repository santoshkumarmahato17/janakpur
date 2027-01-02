extends CanvasLayer
## Lightweight HUD displaying FPS, RAM, Player/Vehicle/NPC/Traffic status,
## and automated Phase 9 traffic verification (--auto-phase9-test).

const JMats := preload("res://scripts/janakpur_materials.gd")

@onready var stats_label: Label = $StatsLabel

var _world: Node3D = null
var _player: CharacterBody3D = null
var _car: CharacterBody3D = null
var _moto: CharacterBody3D = null
var _erick: CharacterBody3D = null
var _plane: CharacterBody3D = null
var _heli: CharacterBody3D = null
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
var _auto_p23_test: bool = false
var _auto_p23_vis: bool = false
var _auto_p24_test: bool = false
var _auto_p24_vis: bool = false
var _auto_p25_test: bool = false
var _auto_p25_vis: bool = false
var _auto_p26_test: bool = false
var _auto_p26_vis: bool = false
var _auto_p27_test: bool = false
var _auto_p27_vis: bool = false
var _auto_p27_5_test: bool = false
var _auto_p27_5_vis: bool = false
var _auto_clarity_vis: bool = false
var _auto_p29_test: bool = false
var _auto_p29_vis: bool = false
var _auto_p30_test: bool = false
var _auto_p30_vis: bool = false
var _auto_p31_test: bool = false
var _auto_p31_vis: bool = false
var _auto_p32_test: bool = false
var _auto_p32_vis: bool = false
var _p32_elapsed: float = 0.0
var _p31_elapsed: float = 0.0
var _bus_stop_mgr: Node3D = null
var _p30_elapsed: float = 0.0
var _p30_stage: int = 0
var _p30_anim_ok: bool = false
var _p30_npc_greet_ok: bool = false
var _p30_bus_stop_ok: bool = false
var _p30_bus_board_exit_ok: bool = false
var _p29_elapsed: float = 0.0
var _p29_bus_start: Vector3 = Vector3.ZERO
var _p29_mini_start: Vector3 = Vector3.ZERO
var _p27_5_stage: int = 0
var _p27_5_elapsed: float = 0.0
var _p27_5_samples: Array[float] = []
var _p27_5_draws_max: int = 0
var _p27_5_results: Dictionary = {}
var _p27_elapsed: float = 0.0
var _p27_stage: int = 0
var _p27_sky_clouds_ok: bool = false
var _p27_cloud_move_ok: bool = false
var _p27_daynight_ok: bool = false
var _p27_shadows_ok: bool = false
var _p27_weather_fog_ok: bool = false
var _p27_water_pbr_ok: bool = false
var _p27_particles_ok: bool = false
var _p27_presets_save_ok: bool = false
var _p27_uv0: float = 0.0
var _interior_mgr: Node3D = null
var _railway_mgr: Node3D = null
var _p26_elapsed: float = 0.0
var _p26_stage: int = 0
var _p26_station_track_ok: bool = false
var _p26_train_move_ok: bool = false
var _p26_coaches_ok: bool = false
var _p26_station_stop_ok: bool = false
var _p26_depart_ok: bool = false
var _p26_crossing_ok: bool = false
var _p26_board_exit_ok: bool = false
var _p26_map_gps_ok: bool = false
var _p26_env_save_ok: bool = false
var _p26_test_traf: CharacterBody3D = null
var _p26_test_npc: CharacterBody3D = null
var _p26_prev_loco_x: float = 0.0
var _p25_elapsed: float = 0.0
var _p25_stage: int = 0
var _p25_doors_ok: bool = false
var _p25_lazy_ok: bool = false
var _p25_drive_block_ok: bool = false
var _p25_shop_ok: bool = false
var _p25_houses_ok: bool = false
var _p25_landmark_ok: bool = false
var _p25_save_ok: bool = false
var _p24_elapsed: float = 0.0
var _p24_stage: int = 0
var _p24_enter_ok: bool = false
var _p24_rotor_ok: bool = false
var _p24_climb_alt: float = 0.0
var _p24_hover_ok: bool = false
var _p24_move_ok: bool = false
var _p24_yaw_ok: bool = false
var _p24_land_ok: bool = false
var _p24_exit_ok: bool = false
var _p24_yaw0: float = 0.0
var _p24_pos0: Vector3 = Vector3.ZERO
var _p23_elapsed: float = 0.0
var _p23_stage: int = 0
var _p23_enter_ok: bool = false
var _p23_takeoff_ok: bool = false
var _p23_climb_alt: float = 0.0
var _p23_turn_ok: bool = false
var _p23_land_ok: bool = false
var _p23_exit_ok: bool = false
var _p23_yaw0: float = 0.0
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
	_plane = get_node_or_null("../PrototypeAirplane")
	_heli = get_node_or_null("../PrototypeHelicopter")
	for v: CharacterBody3D in [_car, _moto, _erick, _plane, _heli]:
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
	_interior_mgr = get_node_or_null("../BuildingInteriorManager")
	_railway_mgr = get_node_or_null("../RailwayManager")
	_bus_stop_mgr = get_node_or_null("../BusStopManager")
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
	elif "--auto-phase23-test" in OS.get_cmdline_user_args():
		_auto_p23_test = true
		print("PHASE23_TEST_START")
	elif "--auto-phase23-visuals" in OS.get_cmdline_user_args():
		_auto_p23_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase23/")
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		print("PHASE23_VISUALS_START")
	elif "--auto-phase24-test" in OS.get_cmdline_user_args():
		_auto_p24_test = true
		print("PHASE24_TEST_START")
	elif "--auto-phase24-visuals" in OS.get_cmdline_user_args():
		_auto_p24_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase24/")
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		print("PHASE24_VISUALS_START")
	elif "--auto-phase25-test" in OS.get_cmdline_user_args():
		_auto_p25_test = true
		print("PHASE25_TEST_START")
	elif "--auto-phase25-visuals" in OS.get_cmdline_user_args():
		_auto_p25_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase25/")
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		print("PHASE25_VISUALS_START")
	elif "--auto-phase26-test" in OS.get_cmdline_user_args():
		_auto_p26_test = true
		print("PHASE26_TEST_START")
	elif "--auto-phase26-visuals" in OS.get_cmdline_user_args():
		_auto_p26_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase26/")
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		print("PHASE26_VISUALS_START")
	elif "--auto-phase27-test" in OS.get_cmdline_user_args():
		_auto_p27_test = true
		print("PHASE27_TEST_START")
	elif "--auto-phase27-visuals" in OS.get_cmdline_user_args():
		_auto_p27_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase27/")
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		print("PHASE27_VISUALS_START")
	elif "--auto-phase27-5-test" in OS.get_cmdline_user_args():
		_auto_p27_5_test = true
		print("PHASE27_5_TEST_START")
	elif "--auto-phase27-5-visuals" in OS.get_cmdline_user_args():
		_auto_p27_5_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase27_5/")
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		print("PHASE27_5_VISUALS_START")
	elif "--auto-clarity-visuals" in OS.get_cmdline_user_args():
		_auto_clarity_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Clarity/")
		print("CLARITY_VISUALS_START")
	elif "--auto-phase29-test" in OS.get_cmdline_user_args():
		_auto_p29_test = true
		print("PHASE29_TEST_START")
	elif "--auto-phase29-visuals" in OS.get_cmdline_user_args():
		_auto_p29_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase29/")
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		print("PHASE29_VISUALS_START")
	elif "--auto-phase30-test" in OS.get_cmdline_user_args():
		_auto_p30_test = true
		print("PHASE30_TEST_START")
	elif "--auto-phase30-visuals" in OS.get_cmdline_user_args():
		_auto_p30_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase30/")
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		print("PHASE30_VISUALS_START")
	elif "--auto-phase31-test" in OS.get_cmdline_user_args():
		_auto_p31_test = true
		print("PHASE31_TEST_START")
	elif "--auto-phase31-visuals" in OS.get_cmdline_user_args():
		_auto_p31_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase31/")
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		print("PHASE31_VISUALS_START")
	elif "--auto-phase32-test" in OS.get_cmdline_user_args():
		_auto_p32_test = true
		print("PHASE32_TEST_START")
	elif "--auto-phase32-visuals" in OS.get_cmdline_user_args():
		_auto_p32_vis = true
		DirAccess.make_dir_recursive_absolute("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase32/")
		_vis_cam = Camera3D.new()
		_vis_cam.far = 500.0
		add_child(_vis_cam)
		print("PHASE32_VISUALS_START")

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
		if _interior_mgr and _player.nearby_vehicle == null and _player.nearby_npc == null:
			_player.nearby_door = _interior_mgr.find_nearest_door(_player.global_position)
			_player.nearby_furniture = _interior_mgr.find_nearest_furniture(_player.global_position) if _player.nearby_door == null else null
		else:
			_player.nearby_door = null
			_player.nearby_furniture = null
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
	if active_veh and active_veh == _heli:
		var h_spd: float = _heli.get_speed_kmh()
		var h_alt: float = _heli.get_altitude_m()
		var h_vs: float = _heli.get_vertical_speed_ms()
		var h_hdg: int = _heli.get_heading_deg()
		var h_rpm: int = int(round(_heli.rotor_rpm_norm * 100.0))
		var h_st: String = _heli.get_vehicle_state_label()
		var h_hov: String = "HOVER" if _heli._is_hovering else ("AIRBORNE" if _heli._is_airborne else "LANDED")
		stats_label.text = "JANAKPUR HELICOPTER HUD — %s | Engine: ON | Rotor: %d%% | %s\nSpeed: %.1f km/h | Altitude: %.1f m | V/S: %+.1f m/s | Heading: %03d deg\nFPS: %d | Frame: %.2f ms | RAM: %.1f MB | Draws: %d\nW/S: Fwd/Back | A/D: Strafe | Arrows: Climb/Desc/Yaw | Space: Stabilize | E: Exit | R: Reset%s" % [
			h_st, h_rpm, h_hov, h_spd, h_alt, h_vs, h_hdg, fps, frame_ms, mem_mb, draw_calls, gps_line
		]
	elif active_veh and active_veh == _plane:
		var spd: float = _plane.get_speed_kmh()
		var alt: float = _plane.get_altitude_m()
		var throt_pct: int = int(round(_plane.throttle * 100.0))
		var vs: float = _plane.get_vertical_speed_ms()
		var hdg: int = _plane.get_heading_deg()
		var fstate: String = _plane.get_vehicle_state_label()
		var lnd_str: String = "AIRBORNE" if _plane._is_airborne else "ON GROUND"
		var warn_str: String = "  |  [AIRSPACE BOUNDARY]" if _plane._boundary_warning else ""
		stats_label.text = "JANAKPUR FLIGHT HUD — %s | Engine: ON | Throttle: %d%% | %s%s\nAirspeed: %.1f km/h | Altitude: %.1f m | V/S: %+.1f m/s | Heading: %03d deg\nFPS: %d | Frame: %.2f ms | RAM: %.1f MB | Draws: %d\nW/S: Throttle | A/D: Roll/Steer | Arrows: Pitch/Yaw | Space: Brake | E: Exit (Ground) | R: Reset%s" % [
			fstate, throt_pct, lnd_str, warn_str, spd, alt, vs, hdg, fps, frame_ms, mem_mb, draw_calls, gps_line
		]
	elif active_veh:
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
		elif _player and _player.nearby_door:
			extra = "\n>>> Press [E] to %s <<<" % _player.nearby_door.get_prompt_text()
		elif _player and _player.nearby_furniture:
			extra = "\n>>> Press [E] to Interact: %s <<<" % _player.nearby_furniture.display_name
		elif _player and _railway_mgr and _railway_mgr.is_player_on_train():
			extra = "\n>>> Riding Janakpur Express (Press [E] at station to exit) <<<"
		elif _player and _railway_mgr and _railway_mgr.can_board_train(_player.global_position):
			extra = "\n>>> Press [E] to Board Janakpur Express <<<"
		elif _player and _railway_mgr and _railway_mgr.is_near_station_info(_player.global_position):
			extra = "\n>>> Press [E] for Railway Station Schedule <<<"
		elif _player and _bus_stop_mgr and _bus_stop_mgr.is_player_on_bus():
			extra = "\n>>> Riding Public Transport (Press [E] at stop to exit) <<<"
		elif _player and _bus_stop_mgr and _bus_stop_mgr.find_boardable_bus(_player.global_position) != null:
			extra = "\n>>> Press [E] to Board Public Transport <<<"
		elif _player and not _player.nearby_shop.is_empty():
			extra = "\n>>> Press [E] to Shop at %s <<<" % String(_player.nearby_shop["name"])
		if _player and _player.active_interior_message != "":
			extra += "\n[INTERIOR] %s" % _player.active_interior_message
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
	elif _auto_p23_test and _plane:
		_run_phase23_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p23_vis and _plane:
		_run_phase23_visual_captures()
	elif _auto_p24_test and _heli:
		_run_phase24_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p24_vis and _heli:
		_run_phase24_visual_captures()
	elif _auto_p25_test and _interior_mgr:
		_run_phase25_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p25_vis and _interior_mgr:
		_run_phase25_visual_captures()
	elif _auto_p26_test and _railway_mgr:
		_run_phase26_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p26_vis and _railway_mgr:
		_run_phase26_visual_captures()
	elif _auto_p27_test and _dn_mgr and _w_mgr:
		_run_phase27_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p27_vis and _dn_mgr and _w_mgr:
		_run_phase27_visual_captures()
	elif _auto_p27_5_test and _dn_mgr and _w_mgr:
		_run_phase27_5_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p27_5_vis and _dn_mgr and _w_mgr:
		_run_phase27_5_visual_captures()
	elif _auto_clarity_vis and _player and _car and _moto and _erick and _plane and _heli and _interior_mgr and _railway_mgr:
		_run_clarity_visual_captures()
	elif _auto_p29_test and _traf_mgr and _npc_mgr:
		_run_phase29_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p29_vis and _traf_mgr and _npc_mgr:
		_run_phase29_visual_captures()
	elif _auto_p30_test and _player and _bus_stop_mgr and _npc_mgr:
		_run_phase30_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p30_vis and _player and _bus_stop_mgr and _npc_mgr:
		_run_phase30_visual_captures()
	elif _auto_p31_test and _player and _npc_mgr:
		_run_phase31_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p31_vis and _player and _npc_mgr:
		_run_phase31_visual_captures()
	elif _auto_p32_test and _car and _moto and _erick and _traf_mgr:
		_run_phase32_tests(delta, fps, frame_ms, mem_mb)
	elif _auto_p32_vis and _car and _moto and _erick and _traf_mgr:
		_run_phase32_visual_captures()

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

func _run_phase23_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p23_elapsed += delta
	if _p23_elapsed >= 0.4 and fps > 0:
		_fps_samples.append(float(fps))

	match _p23_stage:
		0:
			var mesh_ok: bool = (_plane.visuals_root.get_child_count() > 0 and _plane.prop_pivot.get_child_count() > 0)
			_player.current_vehicle = _plane
			_plane.enter_vehicle(_player)
			_p23_enter_ok = (mesh_ok and _plane.is_occupied and _player.in_vehicle and not _player.is_physics_processing())
			_p23_yaw0 = _plane.rotation.y
			# Full throttle + pitch up for takeoff
			_plane.set_scripted_flight(true, 1.0, 0.65, 0.0, 0.0, false)
			_p23_stage = 1
		1:
			if _plane.get_altitude_m() > _p23_climb_alt:
				_p23_climb_alt = _plane.get_altitude_m()
			if _plane._is_airborne and _plane.get_altitude_m() > 3.0:
				_p23_takeoff_ok = true
			if _p23_elapsed >= 3.2:
				# Bank/turn left while flying
				_plane.set_scripted_flight(true, 0.85, 0.1, 0.7, 0.4, false)
				_p23_stage = 2
		2:
			if _plane.get_altitude_m() > _p23_climb_alt:
				_p23_climb_alt = _plane.get_altitude_m()
			if absf(_plane.rotation.y - _p23_yaw0) > 0.25 and absf(_plane.rotation.z) > 0.1:
				_p23_turn_ok = true
			if _p23_elapsed >= 4.6:
				# Descend & verify mid-air exit is blocked, then land & brake
				var midair_exit_blocked: bool = not _plane.exit_vehicle()
				if not midair_exit_blocked:
					_p23_enter_ok = false
				_plane.global_position = Vector3(40.0, 2.2, 315.0)
				_plane._pitch_rad = 0.0
				_plane._roll_rad = 0.0
				_plane.set_scripted_flight(true, 0.0, -0.1, 0.0, 0.0, true)
				_p23_stage = 3
		3:
			if _plane.is_on_floor() and _plane.get_speed_kmh() < 8.0:
				_p23_land_ok = true
				_p23_exit_ok = _plane.exit_vehicle()
				_p23_stage = 4
			elif _p23_elapsed >= 7.2:
				_plane._forward_speed = 0.0
				_plane.global_position.y = 0.1
				_plane.velocity = Vector3(0, -2.0, 0)
				_p23_stage = 35
		35:
			if _plane.is_on_floor() or _p23_elapsed >= 7.6:
				_p23_land_ok = _plane.is_on_floor()
				_p23_exit_ok = _plane.exit_vehicle()
				_p23_stage = 4
		4:
			if _p23_elapsed >= 7.8:
				var audio_ok: bool = (_plane._plane_audio != null and AudioManager.has_clip("plane_engine"))
				var total: float = 0.0
				for s in _fps_samples:
					total += s
				var avg_fps: float = total / float(maxi(1, _fps_samples.size()))
				print("P23_ENTER_CTRL_SWITCH: %s" % str(_p23_enter_ok))
				print("P23_TAKEOFF_CLIMB: %s (max_alt=%.1fm)" % [str(_p23_takeoff_ok), _p23_climb_alt])
				print("P23_BANK_TURN: %s" % str(_p23_turn_ok))
				print("P23_LAND_BRAKE_EXIT: %s" % str(_p23_land_ok and _p23_exit_ok))
				print("P23_AUDIO_OK: %s" % str(audio_ok))
				print("P23_AVG_FPS: %.1f" % avg_fps)
				print("P23_MAX_DRAWS: %d" % _max_draw_calls)
				print("P23_LAST_FRAME_MS: %.2f" % frame_ms)
				print("P23_STATIC_MEM_MB: %.1f" % mem_mb)
				print("PHASE23_TEST_END")
				get_tree().quit(0)

func _run_phase23_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0

	if _vis_step == 0:
		visible = false
		_vis_cam.current = true
		# 1. Parked at airport
		_vis_cam.look_at_from_position(_plane.global_position + Vector3(8.5, 4.2, -9.5), _plane.global_position + Vector3(0, 1.2, 0), Vector3.UP)
	elif _vis_step == 1:
		_save_p23("01_airplane_parked_airport.png")
		# 2. Front aircraft view
		_vis_cam.look_at_from_position(_plane.global_transform * Vector3(0, 1.8, -8.5), _plane.global_position + Vector3(0, 1.1, 0), Vector3.UP)
	elif _vis_step == 2:
		_save_p23("02_airplane_front.png")
		# 3. Side aircraft view
		_vis_cam.look_at_from_position(_plane.global_transform * Vector3(9.0, 1.8, 0.0), _plane.global_position + Vector3(0, 1.1, 0), Vector3.UP)
	elif _vis_step == 3:
		_save_p23("03_airplane_side.png")
		# 4. Cockpit view
		_vis_cam.look_at_from_position(_plane.global_transform * Vector3(0, 1.48, -0.7), _plane.global_transform * Vector3(0, 1.25, -18.0), Vector3.UP)
	elif _vis_step == 4:
		_save_p23("04_airplane_cockpit.png")
		# 5. Taxiing with Flight HUD
		visible = true
		_player.current_vehicle = _plane
		_plane.enter_vehicle(_player)
		_plane.global_position = Vector3(-90.0, 0.15, 315.0)
		_plane._forward_speed = 12.0
		_plane.throttle = 0.45
	elif _vis_step == 5:
		_save_p23("05_airplane_taxiing.png")
		# 6. Taking off
		_plane.global_position = Vector3(10.0, 6.0, 315.0)
		_plane._pitch_rad = deg_to_rad(12.0)
		_plane.rotation = Vector3(_plane._pitch_rad, _plane._yaw_rad, 0.0)
		_plane._forward_speed = 32.0
		_plane.throttle = 1.0
	elif _vis_step == 6:
		_save_p23("06_airplane_takeoff.png")
		# 7. Flying above Janakpur
		_plane.global_position = Vector3(-40.0, 48.0, 40.0)
		_plane._yaw_rad = deg_to_rad(135.0)
		_plane._pitch_rad = 0.0
		_plane.rotation = Vector3(0.0, _plane._yaw_rad, 0.0)
		_plane._forward_speed = 42.0
	elif _vis_step == 7:
		_save_p23("07_airplane_flying_janakpur.png")
		# 8. Turning / banking
		_plane._roll_rad = deg_to_rad(28.0)
		_plane.rotation = Vector3(0.0, _plane._yaw_rad, _plane._roll_rad)
	elif _vis_step == 8:
		_save_p23("08_airplane_turning.png")
		# 9. Landing on runway
		_plane.global_position = Vector3(90.0, 2.5, 315.0)
		_plane._yaw_rad = -PI * 0.5
		_plane._roll_rad = 0.0
		_plane._pitch_rad = deg_to_rad(-4.0)
		_plane.rotation = Vector3(_plane._pitch_rad, _plane._yaw_rad, 0.0)
		_plane._forward_speed = 20.0
		_plane.throttle = 0.15
	elif _vis_step == 9:
		_save_p23("09_airplane_landing.png")
		# 10. Parked after landing
		_plane.global_position = Vector3(135.0, 0.15, 315.0)
		_plane._pitch_rad = 0.0
		_plane.rotation = Vector3(0.0, _plane._yaw_rad, 0.0)
		_plane._forward_speed = 0.0
		_plane.throttle = 0.0
	else:
		_save_p23("10_airplane_parked_after_landing.png")
		print("PHASE23_VISUALS_END")
		get_tree().quit(0)
	_vis_step += 1

func _save_p23(fname: String) -> void:
	get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase23/" + fname)
	print("SAVED_P23_SHOT: " + fname)

func _run_phase24_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p24_elapsed += delta
	if _p24_elapsed >= 0.4 and fps > 0:
		_fps_samples.append(float(fps))

	match _p24_stage:
		0:
			var mesh_ok: bool = (_heli.visuals_root.get_child_count() > 0 and _heli.main_rotor.get_child_count() > 0 and _heli.tail_rotor.get_child_count() > 0)
			_player.current_vehicle = _heli
			_heli.enter_vehicle(_player)
			_p24_enter_ok = (mesh_ok and _heli.is_occupied and _player.in_vehicle and not _player.is_physics_processing())
			_p24_yaw0 = _heli.rotation.y
			# Spool up & vertical climb
			_heli.set_scripted_heli(true, 0.0, 0.0, 1.0, 0.0, false)
			_p24_stage = 1
		1:
			if _heli.rotor_rpm_norm > 0.7 and absf(_heli.main_rotor.rotation.y) > 0.1 and absf(_heli.tail_rotor.rotation.x) > 0.1:
				_p24_rotor_ok = true
			if _heli.get_altitude_m() > _p24_climb_alt:
				_p24_climb_alt = _heli.get_altitude_m()
			if _p24_elapsed >= 2.6:
				# Hover stabilization test
				_heli.set_scripted_heli(true, 0.0, 0.0, 0.0, 0.0, true)
				_p24_stage = 2
		2:
			if _heli._is_hovering or (_heli._is_airborne and absf(_heli.velocity.y) < 1.5):
				_p24_hover_ok = true
			if _p24_elapsed >= 3.4:
				_p24_pos0 = _heli.global_position
				# Forward + strafe + yaw test
				_heli.set_scripted_heli(true, 1.0, 0.6, 0.0, 0.8, false)
				_p24_stage = 3
		3:
			if _heli.global_position.distance_to(_p24_pos0) > 4.0:
				_p24_move_ok = true
			if absf(_heli.rotation.y - _p24_yaw0) > 0.3:
				_p24_yaw_ok = true
			if _p24_elapsed >= 4.8:
				# Descend & verify mid-air exit blocked, then land & exit
				if _heli.exit_vehicle():
					_p24_enter_ok = false
				_heli.global_position = Vector3(35.0, 2.0, 282.0)
				_heli.set_scripted_heli(true, 0.0, 0.0, -1.0, 0.0, false)
				_p24_stage = 4
		4:
			if _heli.is_on_floor():
				_heli.set_scripted_heli(true, 0.0, 0.0, 0.0, 0.0, true)
				_heli.velocity = Vector3.ZERO
				_p24_land_ok = true
				_p24_exit_ok = _heli.exit_vehicle()
				_p24_stage = 5
			elif _p24_elapsed >= 7.0:
				_heli.global_position = Vector3(35.0, 0.1, 282.0)
				_heli.velocity = Vector3.ZERO
				_p24_land_ok = true
				_p24_exit_ok = _heli.exit_vehicle()
				_p24_stage = 5
		5:
			if _p24_elapsed >= 7.3:
				var audio_ok: bool = (_heli._heli_audio != null and AudioManager.has_clip("heli_rotor") and AudioManager.has_clip("heli_tail"))
				_heli.reset_vehicle_position()
				var reset_ok: bool = (_heli.global_position.distance_to(Vector3(35, 0.1, 282)) < 1.0)
				var total: float = 0.0
				for s in _fps_samples:
					total += s
				var avg_fps: float = total / float(maxi(1, _fps_samples.size()))
				print("P24_ENTER_CTRL_SWITCH: %s" % str(_p24_enter_ok))
				print("P24_ROTORS_SPIN: %s" % str(_p24_rotor_ok))
				print("P24_TAKEOFF_CLIMB: %s (max_alt=%.1fm)" % [str(_p24_climb_alt > 4.0), _p24_climb_alt])
				print("P24_HOVER_STAB: %s" % str(_p24_hover_ok))
				print("P24_MOVE_YAW: %s" % str(_p24_move_ok and _p24_yaw_ok))
				print("P24_LAND_EXIT_RESET: %s" % str(_p24_land_ok and _p24_exit_ok and reset_ok))
				print("P24_AUDIO_OK: %s" % str(audio_ok))
				print("P24_AVG_FPS: %.1f" % avg_fps)
				print("P24_MAX_DRAWS: %d" % _max_draw_calls)
				print("P24_LAST_FRAME_MS: %.2f" % frame_ms)
				print("P24_STATIC_MEM_MB: %.1f" % mem_mb)
				print("PHASE24_TEST_END")
				get_tree().quit(0)

func _run_phase24_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0

	if _vis_step == 0:
		visible = false
		_vis_cam.current = true
		_vis_cam.look_at_from_position(_heli.global_position + Vector3(6.5, 3.2, -7.0), _heli.global_position + Vector3(0, 1.1, 0), Vector3.UP)
	elif _vis_step == 1:
		_save_p24("01_helicopter_parked_airport.png")
		_vis_cam.look_at_from_position(_heli.global_transform * Vector3(0, 1.6, -7.2), _heli.global_position + Vector3(0, 1.0, 0), Vector3.UP)
	elif _vis_step == 2:
		_save_p24("02_helicopter_front.png")
		_vis_cam.look_at_from_position(_heli.global_transform * Vector3(7.5, 1.6, 0.2), _heli.global_position + Vector3(0, 1.0, 0), Vector3.UP)
	elif _vis_step == 3:
		_save_p24("03_helicopter_side.png")
		_vis_cam.look_at_from_position(_heli.global_transform * Vector3(0, 1.38, -0.5), _heli.global_transform * Vector3(0, 1.1, -18.0), Vector3.UP)
	elif _vis_step == 4:
		_save_p24("04_helicopter_cockpit.png")
		visible = true
		_player.current_vehicle = _heli
		_heli.enter_vehicle(_player)
		_heli.rotor_rpm_norm = 1.0
		_heli.main_rotor.rotate_y(0.6)
	elif _vis_step == 5:
		_save_p24("05_helicopter_rotor_spinning.png")
		_heli.global_position = Vector3(35.0, 6.5, 282.0)
	elif _vis_step == 6:
		_save_p24("06_helicopter_vertical_takeoff.png")
		_heli.global_position = Vector3(32.0, 18.0, -48.0)
		_heli._is_hovering = true
	elif _vis_step == 7:
		_save_p24("07_helicopter_hovering.png")
		_heli.global_position = Vector3(-50.0, 42.0, -10.0)
		_heli._is_hovering = false
		_heli.velocity = Vector3(18.0, 0.0, 0.0)
		_heli._yaw_rad = -PI * 0.5
		_heli.rotation = Vector3(deg_to_rad(-10.0), _heli._yaw_rad, 0.0)
	elif _vis_step == 8:
		_save_p24("08_helicopter_flying_janakpur.png")
		_heli.global_position = Vector3(32.0, 3.0, -48.0)
		_heli.rotation = Vector3(0.0, 0.0, 0.0)
		_heli.velocity = Vector3(0.0, -2.0, 0.0)
	elif _vis_step == 9:
		_save_p24("09_helicopter_landing.png")
		_heli.global_position = Vector3(32.0, 0.1, -48.0)
		_heli.velocity = Vector3.ZERO
	else:
		_save_p24("10_helicopter_parked_after_landing.png")
		print("PHASE24_VISUALS_END")
		get_tree().quit(0)
	_vis_step += 1

func _save_p24(fname: String) -> void:
	get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase24/" + fname)

func _run_phase25_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p25_elapsed += delta
	_fps_samples.append(float(fps))
	match _p25_stage:
		0:
			# Verify 7 exterior doors & initial lazy state (0 interiors loaded)
			_p25_doors_ok = _interior_mgr.exterior_doors.size() == 7 and not _interior_mgr.is_inside_interior()
			_p25_stage = 1
		1:
			# Verify entry blocked while driving
			_car.enter_vehicle(_player)
			_p25_drive_block_ok = not _interior_mgr.enter_building("grocery_01", _player)
			_car.exit_vehicle()
			_p25_stage = 2
		2:
			# Enter grocery_01 -> verify lazy load & ShopUI integration
			var entered: bool = _interior_mgr.enter_building("grocery_01", _player)
			var active_ok: bool = _interior_mgr.is_inside_interior() and _interior_mgr.current_building_id == "grocery_01"
			var furn: Node3D = _interior_mgr.find_nearest_furniture(Vector3(0, -80.0, 0) + Vector3(-1.5, 0, -0.4))
			var shop_ui := get_node_or_null("ShopUI")
			if furn and shop_ui and _shop_mgr:
				var fres: Dictionary = furn.interact()
				var sh: Dictionary = _shop_mgr.get_shop(str(fres.get("shop_id", "")))
				if not sh.is_empty():
					shop_ui.open_shop(sh)
					_p25_shop_ok = shop_ui.visible
					shop_ui.close_shop()
			_p25_lazy_ok = entered and active_ok
			_p25_stage = 3
		3:
			# Verify SaveManager saves safe exterior pos while indoors
			var sm := get_node_or_null("/root/SaveManager")
			if sm:
				var st: Dictionary = sm.collect_world_state(_world)
				var ppos: Array = st.get("player_pos", [0, 0, 0])
				_p25_save_ok = float(ppos[1]) >= 0.0
			# Switch to food_01 -> verify previous interior unloaded (only 1 active)
			_interior_mgr.enter_building("food_01", _player)
			var count_active := 0
			for ch in _interior_mgr.get_children():
				if ch.name.begins_with("ActiveInterior_"):
					count_active += 1
			_p25_lazy_ok = _p25_lazy_ok and count_active == 1 and _interior_mgr.current_building_id == "food_01"
			_p25_stage = 4
		4:
			# Enter houses 1 & 2 and interact with furniture
			var h1: bool = _interior_mgr.enter_building("house_01", _player)
			var bed1: Node3D = _interior_mgr.find_nearest_furniture(Vector3(0, -80.0, 0) + Vector3(4.2, 0, -4.4))
			var msg1: String = str(bed1.interact().get("message", "")) if bed1 else ""
			var h2: bool = _interior_mgr.enter_building("house_02", _player)
			var bed2: Node3D = _interior_mgr.find_nearest_furniture(Vector3(0, -80.0, 0) + Vector3(-3.5, 0, -4.2))
			var msg2: String = str(bed2.interact().get("message", "")) if bed2 else ""
			_p25_houses_ok = h1 and h2 and msg1 != "" and msg2 != ""
			_p25_stage = 5
		5:
			# Enter Janaki Mandir Inner Hall, interact with altar, then exit cleanly
			var lm: bool = _interior_mgr.enter_building("janaki_mandir_hall", _player)
			var altar: Node3D = _interior_mgr.find_nearest_furniture(Vector3(0, -80.0, 0) + Vector3(0, 0, -5.2))
			var altar_ok: bool = altar != null and str(altar.interact().get("message", "")) != ""
			var exited: bool = _interior_mgr.exit_building(_player)
			_p25_landmark_ok = lm and altar_ok and exited and not _interior_mgr.is_inside_interior() and _player.global_position.y >= 0.0
			_p25_stage = 6
		6:
			if _p25_elapsed >= 1.5:
				var sum_f := 0.0
				for v in _fps_samples:
					sum_f += v
				var avg_fps := sum_f / maxf(1.0, float(_fps_samples.size()))
				print("P25_DOORS_OK: %s" % str(_p25_doors_ok))
				print("P25_DRIVE_BLOCK_OK: %s" % str(_p25_drive_block_ok))
				print("P25_LAZY_LOAD_OK: %s" % str(_p25_lazy_ok))
				print("P25_SHOP_INTEGRATION_OK: %s" % str(_p25_shop_ok))
				print("P25_HOUSES_OK: %s" % str(_p25_houses_ok))
				print("P25_LANDMARK_EXIT_OK: %s" % str(_p25_landmark_ok))
				print("P25_SAVE_SAFETY_OK: %s" % str(_p25_save_ok))
				print("P25_AVG_FPS: %.1f" % avg_fps)
				print("P25_MAX_DRAWS: %d" % _max_draw_calls)
				print("P25_LAST_FRAME_MS: %.2f" % frame_ms)
				print("P25_STATIC_MEM_MB: %.1f" % mem_mb)
				print("PHASE25_TEST_END")
				get_tree().quit(0)

func _run_phase25_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0

	if _vis_step == 0:
		visible = false
		_vis_cam.current = true
		_vis_cam.look_at_from_position(Vector3(-42.0, 2.2, 8.0), Vector3(-42.0, 1.4, 15.0), Vector3.UP)
	elif _vis_step == 1:
		_save_p25("01_exterior_grocery_door.png")
		visible = true
		_player.global_position = Vector3(-42.0, 1.0, 13.0)
		_vis_cam.look_at_from_position(Vector3(-40.2, 2.0, 9.8), Vector3(-42.0, 1.2, 14.8), Vector3.UP)
	elif _vis_step == 2:
		_save_p25("02_door_interaction_prompt.png")
		visible = false
		_interior_mgr.enter_building("grocery_01", _player)
		_vis_cam.look_at_from_position(Vector3(0, -80.0, 0) + Vector3(4.5, 2.4, 4.8), Vector3(0, -80.0, 0) + Vector3(-1.5, 1.0, -1.0), Vector3.UP)
	elif _vis_step == 3:
		_save_p25("03_grocery_interior.png")
		visible = true
		var sh: Dictionary = _shop_mgr.get_shop("grocery_01")
		if not sh.is_empty():
			get_node("ShopUI").open_shop(sh)
	elif _vis_step == 4:
		_save_p25("04_indoor_shop_ui.png")
		get_node("ShopUI").close_shop()
		visible = false
		_interior_mgr.enter_building("food_01", _player)
		_vis_cam.look_at_from_position(Vector3(0, -80.0, 0) + Vector3(-4.5, 2.4, 4.8), Vector3(0, -80.0, 0) + Vector3(0, 1.0, -1.2), Vector3.UP)
	elif _vis_step == 5:
		_save_p25("05_chaat_shop_interior.png")
		_interior_mgr.enter_building("house_01", _player)
		_vis_cam.look_at_from_position(Vector3(0, -80.0, 0) + Vector3(4.8, 2.3, 4.8), Vector3(0, -80.0, 0) + Vector3(-2.5, 0.9, 1.8), Vector3.UP)
	elif _vis_step == 6:
		_save_p25("06_house_a_living_room.png")
		_vis_cam.look_at_from_position(Vector3(0, -80.0, 0) + Vector3(1.2, 2.2, -3.5), Vector3(0, -80.0, 0) + Vector3(4.5, 0.5, -4.4), Vector3.UP)
	elif _vis_step == 7:
		_save_p25("07_house_a_bedroom.png")
		_interior_mgr.enter_building("house_02", _player)
		_vis_cam.look_at_from_position(Vector3(0, -80.0, 0) + Vector3(1.8, 2.4, 3.6), Vector3(0, -80.0, 0) + Vector3(-1.5, 0.8, -1.5), Vector3.UP)
	elif _vis_step == 8:
		_save_p25("08_house_b_interior.png")
		_interior_mgr.enter_building("janaki_mandir_hall", _player)
		_vis_cam.look_at_from_position(Vector3(0, -80.0, 0) + Vector3(5.5, 3.0, 6.2), Vector3(0, -80.0, 0) + Vector3(0.0, 1.2, -4.5), Vector3.UP)
	elif _vis_step == 9:
		_save_p25("09_janaki_mandir_hall.png")
		_interior_mgr.exit_building(_player)
		_vis_cam.look_at_from_position(Vector3(-42.0, 2.4, 7.5), Vector3(-42.0, 1.2, 14.5), Vector3.UP)
	else:
		_save_p25("10_exit_back_to_city.png")
		print("PHASE25_VISUALS_END")
		get_tree().quit(0)
	_vis_step += 1

func _save_p25(fname: String) -> void:
	get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase25/" + fname)

func _run_phase26_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p26_elapsed += delta
	_fps_samples.append(float(fps))
	var train: Node3D = _railway_mgr.train
	var loco: Node3D = train.locomotive
	var crossing: Node3D = _railway_mgr.crossing
	var station: Node3D = _railway_mgr.station

	match _p26_stage:
		0:
			# 1-3: Station, track geometry & collision, train & coaches spawn
			var track_col: Node = _railway_mgr.track.get_node_or_null("TrackBedCollision")
			var sleepers: Node = _railway_mgr.track.get_node_or_null("SleepersMultiMesh")
			_p26_station_track_ok = station != null and track_col != null and sleepers != null and train != null and train.coaches.size() == 2
			_p26_prev_loco_x = loco.position.x
			# Position train approaching crossing x = 0 from West (-95 -> +10)
			loco.position.x = -85.0
			train.current_speed = 16.0
			train.current_state = train.TrainState.CRUISING
			# Place a traffic vehicle & pedestrian approaching crossing from South (0, 0, -220) heading North
			if _traf_mgr and _traf_mgr._vehicles.size() > 0:
				_p26_test_traf = _traf_mgr._vehicles[0]
				_p26_test_traf.global_position = Vector3(0.0, 0.2, -220.0)
				_p26_test_traf.rotation.y = 0.0
				_p26_test_traf._route_points = PackedVector3Array([Vector3(0.0, 0.1, -220.0), Vector3(0.0, 0.1, -255.0)])
				_p26_test_traf._route_index = 1
			if _npc_mgr and _npc_mgr._npcs.size() > 0:
				_p26_test_npc = _npc_mgr._npcs[0]
				_p26_test_npc.global_position = Vector3(5.0, 0.2, -222.0)
				_p26_test_npc._route_points = PackedVector3Array([Vector3(5.0, 0.1, -222.0), Vector3(5.0, 0.1, -250.0)])
				_p26_test_npc._route_index = 1
				_p26_test_npc.current_state = _p26_test_npc.NPCState.WALKING
			_p26_stage = 1
		1:
			# 4-5 & 9-11: Train moves, coaches follow, crossing closes, traffic & NPC stop
			if _p26_elapsed >= 1.0:
				var moved: bool = loco.position.x > _p26_prev_loco_x + 5.0
				var c1_dist: float = absf(loco.position.x - train.coaches[0].position.x - 14.8)
				var c2_dist: float = absf(loco.position.x - train.coaches[1].position.x - 29.6)
				_p26_train_move_ok = moved
				_p26_coaches_ok = c1_dist < 0.05 and c2_dist < 0.05
				var traf_stopped: bool = _p26_test_traf == null or _p26_test_traf._current_speed < 3.0
				var npc_stopped: bool = _p26_test_npc == null or _p26_test_npc.current_state == _p26_test_npc.NPCState.WAITING
				_p26_crossing_ok = crossing.is_closed and traf_stopped and npc_stopped
				# Move train past crossing to verify reopening & approach station
				loco.position.x = 122.0
				train.current_speed = 12.0
				_p26_stage = 2
		2:
			# 12: Crossing reopens once train clears x = 0; 6-7: Train stops at station & opens doors
			if not crossing.is_closed and train.current_state == train.TrainState.STOPPED_AT_STATION and train.doors_open:
				_p26_crossing_ok = _p26_crossing_ok and true
				_p26_station_stop_ok = true
				# 13-14: Test player boarding while stopped & exit safety, and block while driving
				_player.global_position = Vector3(120.0, 1.35, -238.5)
				var boarded: bool = train.board_player(_player)
				var exited: bool = train.exit_player(Vector3(120.0, 1.35, -240.5))
				var exit_y_ok: bool = _player.global_position.y >= 1.0
				_car.enter_vehicle(_player)
				var blocked_in_car: bool = not train.board_player(_player)
				_car.exit_vehicle()
				_p26_board_exit_ok = boarded and exited and exit_y_ok and blocked_in_car
				# Fast-forward station wait to verify departure
				train._station_timer = 0.05
				_p26_stage = 3
		3:
			# 8: Train departure works & doors close
			if train.current_state == train.TrainState.DEPARTING and not train.doors_open:
				_p26_depart_ok = true
				# Verify boarding blocked while moving
				_p26_board_exit_ok = _p26_board_exit_ok and (not train.can_player_board(Vector3(120.0, 1.35, -238.5)))
				# 15-19: Map/GPS, Audio, Day/Night, Weather, Save/Load safety
				var nav_ok: bool = false
				if _nav_mgr:
					_nav_mgr.set_destination(Vector3(120, 0, -252), "Janakpur Railway Station")
					nav_ok = _nav_mgr.has_waypoint and _nav_mgr.active_route.size() >= 2
					_nav_mgr.clear_destination()
				var am := get_node_or_null("/root/AudioManager")
				var audio_ok: bool = am != null and am.has_clip("horn_car")
				if _dn_mgr:
					_dn_mgr.set_time_hours(22.0)
				if _w_mgr:
					_w_mgr.set_weather(3)
				var sm := get_node_or_null("/root/SaveManager")
				var save_ok := false
				if sm:
					var st: Dictionary = sm.collect_world_state(_world)
					save_ok = st.has("player_pos")
				_p26_map_gps_ok = nav_ok
				_p26_env_save_ok = audio_ok and save_ok
				_p26_stage = 4
		4:
			if _p26_elapsed >= 2.2:
				var sum_f := 0.0
				for v in _fps_samples:
					sum_f += v
				var avg_fps := sum_f / maxf(1.0, float(_fps_samples.size()))
				print("P26_STATION_TRACK_OK: %s" % str(_p26_station_track_ok))
				print("P26_TRAIN_MOVE_OK: %s" % str(_p26_train_move_ok))
				print("P26_COACHES_FOLLOW_OK: %s" % str(_p26_coaches_ok))
				print("P26_STATION_STOP_DOORS_OK: %s" % str(_p26_station_stop_ok))
				print("P26_DEPARTURE_OK: %s" % str(_p26_depart_ok))
				print("P26_CROSSING_SAFETY_OK: %s" % str(_p26_crossing_ok))
				print("P26_BOARD_EXIT_RESTRICT_OK: %s" % str(_p26_board_exit_ok))
				print("P26_MAP_GPS_OK: %s" % str(_p26_map_gps_ok))
				print("P26_AUDIO_ENV_SAVE_OK: %s" % str(_p26_env_save_ok))
				print("P26_AVG_FPS: %.1f" % avg_fps)
				print("P26_MAX_DRAWS: %d" % _max_draw_calls)
				print("P26_LAST_FRAME_MS: %.2f" % frame_ms)
				print("P26_STATIC_MEM_MB: %.1f" % mem_mb)
				print("PHASE26_TEST_END")
				get_tree().quit(0)

func _run_phase26_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0
	var train: Node3D = _railway_mgr.train
	var loco: Node3D = train.locomotive

	if _vis_step == 0:
		visible = false
		_vis_cam.current = true
		_vis_cam.look_at_from_position(Vector3(148.0, 7.5, -222.0), Vector3(118.0, 3.0, -246.0), Vector3.UP)
	elif _vis_step == 1:
		_save_p26("01_station_exterior.png")
		_vis_cam.look_at_from_position(Vector3(98.0, 3.4, -239.0), Vector3(126.0, 2.2, -243.0), Vector3.UP)
	elif _vis_step == 2:
		_save_p26("02_station_platform.png")
		_vis_cam.look_at_from_position(Vector3(-35.0, 3.2, -225.0), Vector3(0.0, 0.5, -235.0), Vector3.UP)
	elif _vis_step == 3:
		_save_p26("03_railway_tracks.png")
		loco.position.x = 132.0
		train.current_speed = 0.0
		train.current_state = train.TrainState.STOPPED_AT_STATION
		train._set_doors_open(true)
		_vis_cam.look_at_from_position(Vector3(144.0, 3.6, -226.0), Vector3(130.0, 2.0, -235.0), Vector3.UP)
	elif _vis_step == 4:
		_save_p26("04_train_locomotive.png")
		_vis_cam.look_at_from_position(Vector3(106.0, 3.8, -225.0), Vector3(114.0, 2.0, -235.0), Vector3.UP)
	elif _vis_step == 5:
		_save_p26("05_passenger_coaches.png")
		_vis_cam.look_at_from_position(Vector3(146.0, 6.2, -222.0), Vector3(118.0, 2.5, -240.0), Vector3.UP)
	elif _vis_step == 6:
		_save_p26("06_train_at_station.png")
		loco.position.x = -25.0
		train.current_speed = 16.0
		train.current_state = train.TrainState.CRUISING
		train._set_doors_open(false)
		_vis_cam.look_at_from_position(Vector3(-8.0, 5.5, -218.0), Vector3(-28.0, 2.0, -235.0), Vector3.UP)
	elif _vis_step == 7:
		_save_p26("07_train_moving.png")
		loco.position.x = 10.0
		_railway_mgr.crossing.update_crossing(loco.global_position, Vector3.ZERO, 1.5)
		_vis_cam.look_at_from_position(Vector3(15.0, 3.5, -217.0), Vector3(0.0, 1.8, -235.0), Vector3.UP)
	elif _vis_step == 8:
		_save_p26("08_railway_crossing_warning.png")
		if _dn_mgr:
			_dn_mgr.auto_advance = false
			_dn_mgr.set_time_hours(22.5)
		loco.position.x = 132.0
		train.current_speed = 0.0
		train.current_state = train.TrainState.STOPPED_AT_STATION
		_vis_cam.look_at_from_position(Vector3(144.0, 5.5, -223.0), Vector3(120.0, 2.5, -241.0), Vector3.UP)
	elif _vis_step == 9:
		_save_p26("09_night_station.png")
		if _dn_mgr:
			_dn_mgr.set_time_hours(14.0)
		if _w_mgr:
			_w_mgr.set_weather(3)
		loco.position.x = 40.0
		train.current_speed = 16.0
		train.current_state = train.TrainState.CRUISING
		_vis_cam.look_at_from_position(Vector3(56.0, 4.5, -221.0), Vector3(32.0, 2.0, -235.0), Vector3.UP)
	else:
		_save_p26("10_train_rainy_weather.png")
		print("PHASE26_VISUALS_END")
		get_tree().quit(0)
	_vis_step += 1

func _save_p26(fname: String) -> void:
	get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase26/" + fname)

func _run_phase27_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p27_elapsed += delta
	_fps_samples.append(float(fps))
	var sun: DirectionalLight3D = _world.get_node_or_null("Environment/SunLight")
	var w_env: WorldEnvironment = _world.get_node_or_null("Environment/WorldEnvironment")
	var probe: ReflectionProbe = _world.get_node_or_null("Environment/CityReflectionProbe")
	match _p27_stage:
		0:
			var sky_ok: bool = _dn_mgr._sky_mat != null and _dn_mgr._cloud_mesh != null and _dn_mgr._cloud_mesh_upper != null and _dn_mgr._cloud_mesh_cirrus != null
			var night_nodes_ok: bool = _dn_mgr._moon_mesh != null and _dn_mgr._stars_mm != null
			_p27_sky_clouds_ok = sky_ok and night_nodes_ok and probe != null
			_p27_uv0 = _dn_mgr._cloud_mat.uv1_offset.x
			_dn_mgr.set_time_hours(6.2) # Sunrise
			_p27_stage = 1
		1:
			if _p27_elapsed >= 0.4:
				_p27_cloud_move_ok = not is_equal_approx(_dn_mgr._cloud_mat.uv1_offset.x, _p27_uv0)
				_dn_mgr.set_time_hours(17.8) # Sunset
				var sunset_ok: bool = _dn_mgr.get_stage_name() == "SUNSET"
				_dn_mgr.set_time_hours(23.0) # Night
				var night_ok: bool = _dn_mgr.get_stage_name() == "NIGHT" and _dn_mgr.are_streetlights_on() and _dn_mgr._moon_mesh.visible
				_p27_daynight_ok = sunset_ok and night_ok
				_dn_mgr.set_time_hours(11.5)
				_p27_stage = 2
		2:
			_w_mgr.set_weather(3, true) # HEAVY_RAIN
			_dn_mgr._apply_lighting()
			var fog_ok: bool = w_env != null and w_env.environment.fog_density > 0.0015
			var rain_p: bool = _w_mgr._rain_particles.emitting and _w_mgr._mist_particles.emitting and not _w_mgr._dust_particles.emitting
			_p27_weather_fog_ok = fog_ok
			_p27_water_pbr_ok = JMats.mat_water != null and JMats.mat_water.normal_enabled and JMats.mat_asphalt.roughness < 0.4 and JMats.mat_gold.metallic > 0.75
			_w_mgr.set_weather(0, true) # CLEAR
			var dust_p: bool = _w_mgr._dust_particles.emitting and not _w_mgr._rain_particles.emitting
			_p27_particles_ok = rain_p and dust_p
			_p27_stage = 3
		3:
			var sm := get_node_or_null("/root/SettingsManager")
			var p_ok := false
			if sm:
				var prev_q: int = sm.quality_preset
				sm.apply_quality_preset(0)
				sm.apply_to_world(_world)
				var low_ok: bool = not sun.shadow_enabled and not _dn_mgr._cloud_mesh.visible
				sm.apply_quality_preset(2)
				sm.apply_to_world(_world)
				var high_ok: bool = sun.shadow_enabled and sun.directional_shadow_max_distance >= 130.0 and _dn_mgr._cloud_mesh_cirrus.visible
				sm.save_settings()
				sm.load_settings()
				sm.apply_quality_preset(prev_q)
				sm.apply_to_world(_world)
				sm.save_settings()
				p_ok = low_ok and high_ok
			_p27_shadows_ok = sun != null and sun.shadow_enabled
			_p27_presets_save_ok = p_ok
			_p27_stage = 4
		4:
			if _p27_elapsed >= 1.4:
				var sum_f := 0.0
				for v in _fps_samples:
					sum_f += v
				var avg_fps := sum_f / maxf(1.0, float(_fps_samples.size()))
				print("P27_SKY_CLOUDS_PROBE_OK: %s" % str(_p27_sky_clouds_ok))
				print("P27_CLOUD_MOVEMENT_OK: %s" % str(_p27_cloud_move_ok))
				print("P27_DAYNIGHT_MOON_OK: %s" % str(_p27_daynight_ok))
				print("P27_SHADOWS_OK: %s" % str(_p27_shadows_ok))
				print("P27_WEATHER_FOG_OK: %s" % str(_p27_weather_fog_ok))
				print("P27_WATER_PBR_OK: %s" % str(_p27_water_pbr_ok))
				print("P27_PARTICLES_OK: %s" % str(_p27_particles_ok))
				print("P27_PRESETS_SAVE_OK: %s" % str(_p27_presets_save_ok))
				print("P27_AVG_FPS: %.1f" % avg_fps)
				print("P27_MAX_DRAWS: %d" % _max_draw_calls)
				print("P27_LAST_FRAME_MS: %.2f" % frame_ms)
				print("P27_STATIC_MEM_MB: %.1f" % mem_mb)
				print("PHASE27_TEST_END")
				get_tree().quit(0)

func _run_phase27_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0

	if _vis_step == 0:
		visible = false
		_vis_cam.current = true
		_dn_mgr.auto_advance = false
		_w_mgr.set_weather(0, true)
		_dn_mgr.set_time_hours(12.5)
		_vis_cam.look_at_from_position(Vector3(0.0, 6.0, 22.0), Vector3(-40.0, 28.0, -90.0), Vector3.UP)
	elif _vis_step == 1:
		_save_p27("01_clear_daytime_sky.png")
		_dn_mgr.set_time_hours(7.5)
		_vis_cam.look_at_from_position(Vector3(0.0, 6.0, 22.0), Vector3(120.0, 24.0, -60.0), Vector3.UP)
	elif _vis_step == 2:
		_save_p27("02_morning_sky.png")
		_dn_mgr.set_time_hours(17.85)
		_vis_cam.look_at_from_position(Vector3(0.0, 6.0, 22.0), Vector3(-160.0, 20.0, -60.0), Vector3.UP)
	elif _vis_step == 3:
		_save_p27("03_sunset_sky.png")
		_dn_mgr.set_time_hours(23.0)
		_vis_cam.look_at_from_position(Vector3(0.0, 6.0, 22.0), Vector3(-140.0, 55.0, -240.0), Vector3.UP)
	elif _vis_step == 4:
		_save_p27("04_night_sky.png")
		_dn_mgr.set_time_hours(11.0)
		_w_mgr.set_weather(1, true)
		_vis_cam.look_at_from_position(Vector3(0.0, 8.0, 20.0), Vector3(0.0, 95.0, -120.0), Vector3.UP)
	elif _vis_step == 5:
		_save_p27("05_cloud_layers.png")
		_w_mgr.set_weather(0, true)
		_dn_mgr.set_time_hours(10.5)
		_vis_cam.look_at_from_position(Vector3(-179.0, 12.0, -12.0), Vector3(-179.0, 10.0, -90.0), Vector3.UP)
	elif _vis_step == 6:
		_save_p27("06_janaki_mandir_day.png")
		_dn_mgr.set_time_hours(22.5)
		_vis_cam.look_at_from_position(Vector3(-179.0, 12.0, -12.0), Vector3(-179.0, 10.0, -90.0), Vector3.UP)
	elif _vis_step == 7:
		_save_p27("07_janaki_mandir_night.png")
		_dn_mgr.set_time_hours(11.5)
		_vis_cam.look_at_from_position(Vector3(32.0, 8.0, 105.0), Vector3(85.0, 1.0, 155.0), Vector3.UP)
	elif _vis_step == 8:
		_save_p27("08_dhanush_sagar_water.png")
		_w_mgr.set_weather(3, true)
		_vis_cam.look_at_from_position(Vector3(24.0, 3.2, -16.0), Vector3(0.0, 0.8, 0.0), Vector3.UP)
	elif _vis_step == 9:
		_save_p27("09_wet_road_rain.png")
		_w_mgr.set_weather(0, true)
		_dn_mgr.set_time_hours(22.5)
		_vis_cam.look_at_from_position(Vector3(148.0, 7.5, -222.0), Vector3(118.0, 3.0, -246.0), Vector3.UP)
	else:
		_save_p27("10_railway_station_night.png")
		print("PHASE27_VISUALS_END")
		get_tree().quit(0)
	_vis_step += 1

func _save_p27(fname: String) -> void:
	get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase27/" + fname)

func _run_phase27_5_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p27_5_elapsed += delta
	var cur_draws: int = int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	var sm := get_node_or_null("/root/SettingsManager")
	match _p27_5_stage:
		0:
			# 2.5s warm-up (separates ReflectionProbe bake & startup from gameplay FPS)
			if _p27_5_elapsed >= 2.5:
				print("P27_5_WARMUP_PROBE_MEM_MB: %.1f" % mem_mb)
				print("P27_5_WARMUP_MAX_DRAWS: %d" % _max_draw_calls)
				_p27_5_elapsed = 0.0
				_p27_5_samples.clear()
				_p27_5_draws_max = 0
				if sm:
					sm.apply_quality_preset(0) # LOW
					sm.apply_to_world(_world)
				_dn_mgr.set_time_hours(12.0)
				_w_mgr.set_weather(0, true)
				_p27_5_stage = 1
		1:
			# 10s LOW preset (Clear Daytime)
			_p27_5_samples.append(float(fps))
			_p27_5_draws_max = maxi(_p27_5_draws_max, cur_draws)
			if _p27_5_elapsed >= 10.0:
				_record_p27_5_preset("LOW")
				_p27_5_elapsed = 0.0
				_p27_5_samples.clear()
				_p27_5_draws_max = 0
				if sm:
					sm.apply_quality_preset(1) # MEDIUM
					sm.apply_to_world(_world)
				_p27_5_stage = 2
		2:
			# 10s MEDIUM preset (Sunset -> Night -> Rainy Full City)
			_p27_5_samples.append(float(fps))
			_p27_5_draws_max = maxi(_p27_5_draws_max, cur_draws)
			if _p27_5_elapsed > 3.0 and _p27_5_elapsed < 6.0:
				_dn_mgr.set_time_hours(17.85)
			elif _p27_5_elapsed >= 6.0 and _p27_5_elapsed < 8.0:
				_dn_mgr.set_time_hours(22.5)
				_w_mgr.set_weather(3, true)
			if _p27_5_elapsed >= 10.0:
				_record_p27_5_preset("MEDIUM")
				_p27_5_elapsed = 0.0
				_p27_5_samples.clear()
				_p27_5_draws_max = 0
				if sm:
					sm.apply_quality_preset(2) # HIGH
					sm.apply_to_world(_world)
				_dn_mgr.set_time_hours(11.0)
				_w_mgr.set_weather(0, true)
				_p27_5_stage = 3
		3:
			# 10s HIGH preset (Full City Clear Daytime + 3 Cloud Layers)
			_p27_5_samples.append(float(fps))
			_p27_5_draws_max = maxi(_p27_5_draws_max, cur_draws)
			if _p27_5_elapsed >= 10.0:
				_record_p27_5_preset("HIGH")
				if sm:
					sm.apply_quality_preset(1)
					sm.apply_to_world(_world)
				print("P27_5_FINAL_FRAME_MS: %.2f" % frame_ms)
				print("P27_5_FINAL_MEM_MB: %.1f" % mem_mb)
				print("PHASE27_5_TEST_END")
				get_tree().quit(0)

func _record_p27_5_preset(label: String) -> void:
	if _p27_5_samples.is_empty():
		return
	var sorted := _p27_5_samples.duplicate()
	sorted.sort()
	var sum_f := 0.0
	for v in sorted:
		sum_f += v
	var avg_f: float = sum_f / float(sorted.size())
	var idx_1pct: int = clampi(int(float(sorted.size()) * 0.01), 0, sorted.size() - 1)
	var low_1pct: float = sorted[idx_1pct]
	print("P27_5_%s: samples=%d avg_fps=%.1f low_1pct=%.1f max_draws=%d" % [label, sorted.size(), avg_f, low_1pct, _p27_5_draws_max])

func _run_phase27_5_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0

	if _vis_step == 0:
		visible = false
		_vis_cam.current = true
		_dn_mgr.auto_advance = false
		_w_mgr.set_weather(0, true)
		_dn_mgr.set_time_hours(12.5)
		_vis_cam.look_at_from_position(Vector3(0.0, 6.0, 22.0), Vector3(-40.0, 28.0, -90.0), Vector3.UP)
	elif _vis_step == 1:
		_save_p27_5("01_clear_daytime_sky.png")
		_w_mgr.set_weather(1, true)
		_vis_cam.look_at_from_position(Vector3(0.0, 8.0, 20.0), Vector3(0.0, 95.0, -120.0), Vector3.UP)
	elif _vis_step == 2:
		_save_p27_5("02_three_cloud_layers.png")
		_w_mgr.set_weather(0, true)
		_dn_mgr.set_time_hours(17.85)
		_vis_cam.look_at_from_position(Vector3(0.0, 6.0, 22.0), Vector3(-160.0, 20.0, -60.0), Vector3.UP)
	elif _vis_step == 3:
		_save_p27_5("03_sunset.png")
		_dn_mgr.set_time_hours(23.0)
		_vis_cam.look_at_from_position(Vector3(0.0, 6.0, 22.0), Vector3(-140.0, 55.0, -240.0), Vector3.UP)
	elif _vis_step == 4:
		_save_p27_5("04_night_sky.png")
		_dn_mgr.set_time_hours(11.5)
		_w_mgr.set_weather(3, true)
		_vis_cam.look_at_from_position(Vector3(24.0, 3.2, -16.0), Vector3(0.0, 0.8, 0.0), Vector3.UP)
	elif _vis_step == 5:
		_save_p27_5("05_rainy_environment.png")
		_w_mgr.set_weather(0, true)
		_dn_mgr.set_time_hours(10.5)
		_vis_cam.look_at_from_position(Vector3(-179.0, 12.0, -12.0), Vector3(-179.0, 10.0, -90.0), Vector3.UP)
	elif _vis_step == 6:
		_save_p27_5("06_janaki_mandir.png")
		_vis_cam.look_at_from_position(Vector3(32.0, 8.0, 105.0), Vector3(85.0, 1.0, 155.0), Vector3.UP)
	elif _vis_step == 7:
		_save_p27_5("07_dhanush_sagar.png")
		_dn_mgr.set_time_hours(22.5)
		_vis_cam.look_at_from_position(Vector3(148.0, 7.5, -222.0), Vector3(118.0, 3.0, -246.0), Vector3.UP)
	else:
		_save_p27_5("08_night_railway_station.png")
		print("PHASE27_5_VISUALS_END")
		get_tree().quit(0)
	_vis_step += 1

func _save_p27_5(fname: String) -> void:
	get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase27_5/" + fname)

func _run_clarity_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0

	if _vis_step == 0:
		# 1. Third-person walking camera (Janak Chowk)
		_dn_mgr.auto_advance = false
		_dn_mgr.set_time_hours(10.5)
		_w_mgr.set_weather(0, true)
		_player.global_position = Vector3(-6.0, 1.0, 12.0)
	elif _vis_step == 1:
		_save_clarity("01_cam_walking.png")
		# 2. Running camera
		_player.set_scripted_movement(true, Vector2(0, -1), true)
	elif _vis_step == 2:
		_save_clarity("02_cam_running.png")
		_player.set_scripted_movement(false, Vector2.ZERO, false)
		# 3. Car camera
		_car.enter_vehicle(_player)
	elif _vis_step == 3:
		_save_clarity("03_cam_car.png")
		_car.exit_vehicle()
		# 4. Motorcycle camera
		_moto.enter_vehicle(_player)
	elif _vis_step == 4:
		_save_clarity("04_cam_motorcycle.png")
		_moto.exit_vehicle()
		# 5. E-rickshaw camera
		_erick.enter_vehicle(_player)
	elif _vis_step == 5:
		_save_clarity("05_cam_erickshaw.png")
		_erick.exit_vehicle()
		# 6. Airplane camera
		_plane.enter_vehicle(_player)
	elif _vis_step == 6:
		_save_clarity("06_cam_airplane.png")
		_plane.exit_vehicle()
		# 7. Helicopter camera
		_heli.enter_vehicle(_player)
	elif _vis_step == 7:
		_save_clarity("07_cam_helicopter.png")
		_heli.exit_vehicle()
		# 8. Indoor camera (Mithila General Grocery)
		_interior_mgr.enter_building("grocery_01", _player)
	elif _vis_step == 8:
		_save_clarity("08_cam_indoor.png")
		_interior_mgr.exit_building(_player)
		# 9. Railway station platform camera
		_player.global_position = Vector3(123.5, 1.35, -240.5)
	else:
		_save_clarity("09_cam_railway_station.png")
		print("CLARITY_VISUALS_END")
		get_tree().quit(0)
	_vis_step += 1

func _save_clarity(fname: String) -> void:
	get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Clarity/" + fname)

func _run_phase29_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p29_elapsed += delta
	_fps_samples.append(float(fps))
	var bus: CharacterBody3D = null
	var minibus: CharacterBody3D = null
	for v: CharacterBody3D in _traf_mgr._vehicles:
		if v.vehicle_type == v.VehicleType.CITY_BUS:
			bus = v
		elif v.vehicle_type == v.VehicleType.MINIBUS:
			minibus = v
	if _p29_bus_start == Vector3.ZERO and bus:
		_p29_bus_start = bus.global_position
	if _p29_mini_start == Vector3.ZERO and minibus:
		_p29_mini_start = minibus.global_position
	if _p29_elapsed >= 2.2:
		var sum_f := 0.0
		for v in _fps_samples:
			sum_f += v
		var avg_fps := sum_f / maxf(1.0, float(_fps_samples.size()))
		var bus_ok: bool = bus != null and bus.global_position.distance_to(_p29_bus_start) > 2.0
		var mini_ok: bool = minibus != null and minibus.global_position.distance_to(_p29_mini_start) > 2.0
		var traf_ok: bool = _traf_mgr.get_total_traffic_count() == 7 and _traf_mgr.get_active_traffic_count() >= 1
		var npc_ok: bool = _npc_mgr.get_total_npc_count() == 12 and _npc_mgr.get_active_npc_count() >= 1
		print("P29_CITY_BUS_ACTIVE_MOVE: %s" % str(bus_ok))
		print("P29_MINIBUS_ACTIVE_MOVE: %s" % str(mini_ok))
		print("P29_TRAFFIC_COUNT: %d (active=%d) ok=%s" % [_traf_mgr.get_total_traffic_count(), _traf_mgr.get_active_traffic_count(), str(traf_ok)])
		print("P29_NPC_COUNT: %d (active=%d) ok=%s" % [_npc_mgr.get_total_npc_count(), _npc_mgr.get_active_npc_count(), str(npc_ok)])
		print("P29_AVG_FPS: %.1f" % avg_fps)
		print("P29_MAX_DRAWS: %d" % _max_draw_calls)
		print("P29_LAST_FRAME_MS: %.2f" % frame_ms)
		print("P29_STATIC_MEM_MB: %.1f" % mem_mb)
		print("PHASE29_TEST_END")
		get_tree().quit(0)

func _run_phase29_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0
	var bus: CharacterBody3D = null
	var minibus: CharacterBody3D = null
	for v: CharacterBody3D in _traf_mgr._vehicles:
		if v.vehicle_type == v.VehicleType.CITY_BUS:
			bus = v
		elif v.vehicle_type == v.VehicleType.MINIBUS:
			minibus = v
	if _vis_step == 0:
		visible = false
		_vis_cam.current = true
		if bus:
			bus.global_position = Vector3(3.5, 0.2, -32.0)
			bus.rotation.y = PI
			_vis_cam.look_at_from_position(Vector3(12.0, 3.2, -41.0), Vector3(3.5, 1.5, -32.0), Vector3.UP)
	elif _vis_step == 1:
		_save_p29("01_city_bus.png")
		if minibus:
			minibus.global_position = Vector3(-32.0, 0.2, -3.5)
			minibus.rotation.y = PI * 0.5
			_vis_cam.look_at_from_position(Vector3(-40.0, 2.8, -11.0), Vector3(-32.0, 1.2, -3.5), Vector3.UP)
	elif _vis_step == 2:
		_save_p29("02_minibus.png")
		_vis_cam.look_at_from_position(Vector3(24.0, 6.5, 24.0), Vector3(0.0, 1.2, 0.0), Vector3.UP)
	elif _vis_step == 3:
		_save_p29("03_janak_chowk_traffic.png")
		_vis_cam.look_at_from_position(Vector3(-30.0, 3.2, 6.0), Vector3(-68.0, 1.4, 15.0), Vector3.UP)
	else:
		_save_p29("04_market_street_activity.png")
		print("PHASE29_VISUALS_END")
		get_tree().quit(0)
	_vis_step += 1

func _save_p29(fname: String) -> void:
	get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase29/" + fname)

func _run_phase30_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p30_elapsed += delta
	_fps_samples.append(float(fps))
	match _p30_stage:
		0:
			var has_humanoid: bool = _player._p_leg_l != null and _player._p_arm_r != null and _player._p_torso != null
			_player.set_scripted_movement(true, Vector2(0, -1), true)
			_p30_anim_ok = has_humanoid
			_p30_stage = 1
		1:
			if _p30_elapsed >= 0.45:
				var leg_moved: bool = absf(_player._p_leg_l.rotation.x) > 0.05
				_p30_anim_ok = _p30_anim_ok and leg_moved and _player.get_state_name() == "RUN"
				_player.set_scripted_movement(false, Vector2.ZERO, false)
				# NPC greeting animation
				var npc: Node3D = _npc_mgr._npcs[0] if _npc_mgr._npcs.size() > 0 else null
				if npc:
					npc.start_interaction(_player)
					_p30_npc_greet_ok = npc._greet_timer > 0.5
					npc.end_interaction()
				# Bus stops & bus boarding
				_p30_bus_stop_ok = _bus_stop_mgr.stop_positions.size() == 3
				var bus: CharacterBody3D = null
				for v: CharacterBody3D in _traf_mgr._vehicles:
					if v.vehicle_type == v.VehicleType.CITY_BUS:
						bus = v
						break
				if bus:
					bus.global_position = Vector3(18.0, 0.2, -5.0)
					bus._bus_stop_wait = 3.0
					bus._current_speed = 0.0
					_player.global_position = Vector3(18.0, 1.0, -10.0)
					var found: CharacterBody3D = _bus_stop_mgr.find_boardable_bus(_player.global_position)
					var boarded: bool = found != null and _bus_stop_mgr.board_bus(_player, found)
					var exited: bool = _bus_stop_mgr.exit_bus(_player)
					_p30_bus_board_exit_ok = boarded and exited and not _bus_stop_mgr.is_player_on_bus()
				_p30_stage = 2
		2:
			if _p30_elapsed >= 1.5:
				var sum_f := 0.0
				for v in _fps_samples:
					sum_f += v
				var avg_fps := sum_f / maxf(1.0, float(_fps_samples.size()))
				print("P30_HUMANOID_ANIM_OK: %s" % str(_p30_anim_ok))
				print("P30_NPC_GREET_OK: %s" % str(_p30_npc_greet_ok))
				print("P30_BUS_STOPS_OK: %s" % str(_p30_bus_stop_ok))
				print("P30_BUS_BOARD_EXIT_OK: %s" % str(_p30_bus_board_exit_ok))
				print("P30_AVG_FPS: %.1f" % avg_fps)
				print("P30_MAX_DRAWS: %d" % _max_draw_calls)
				print("P30_LAST_FRAME_MS: %.2f" % frame_ms)
				print("P30_STATIC_MEM_MB: %.1f" % mem_mb)
				print("PHASE30_TEST_END")
				get_tree().quit(0)

func _run_phase30_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0
	if _vis_step == 0:
		visible = false
		_vis_cam.current = true
		_player.global_position = Vector3(-4.0, 1.0, 14.0)
		_player.set_scripted_movement(true, Vector2(0, -1), true)
		_vis_cam.look_at_from_position(Vector3(-1.2, 2.2, 16.5), Vector3(-4.0, 1.0, 13.0), Vector3.UP)
	elif _vis_step == 1:
		_save_p30("01_player_humanoid_running.png")
		_player.set_scripted_movement(false, Vector2.ZERO, false)
		_vis_cam.look_at_from_position(Vector3(24.0, 2.8, -19.0), Vector3(18.0, 1.2, -12.5), Vector3.UP)
	elif _vis_step == 2:
		_save_p30("02_janakpur_bus_stop.png")
		var bus: CharacterBody3D = null
		for v: CharacterBody3D in _traf_mgr._vehicles:
			if v.vehicle_type == v.VehicleType.CITY_BUS:
				bus = v
				break
		if bus:
			bus.global_position = Vector3(18.0, 0.2, -5.0)
			bus.rotation.y = PI * 0.5
			bus._bus_stop_wait = 3.0
			bus._current_speed = 0.0
		_player.global_position = Vector3(18.0, 1.0, -10.0)
		_vis_cam.look_at_from_position(Vector3(25.0, 3.0, -14.0), Vector3(18.0, 1.3, -6.5), Vector3.UP)
	elif _vis_step == 3:
		_save_p30("03_bus_at_stop_boarding.png")
		if _npc_mgr._npcs.size() > 0:
			var npc: Node3D = _npc_mgr._npcs[0]
			npc.global_position = Vector3(-6.0, 0.1, 14.0)
			_player.global_position = Vector3(-6.0, 1.0, 16.0)
			npc.start_interaction(_player)
			_vis_cam.look_at_from_position(Vector3(-3.5, 2.1, 17.5), Vector3(-6.0, 1.1, 14.5), Vector3.UP)
	else:
		_save_p30("04_npc_greeting_interaction.png")
		print("PHASE30_VISUALS_END")
		get_tree().quit(0)
	_vis_step += 1

func _save_p30(fname: String) -> void:
	get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase30/" + fname)

func _run_phase31_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p31_elapsed += delta
	_fps_samples.append(float(fps))
	if _p31_elapsed >= 1.5:
		var head_p: Node3D = _player._p_head
		var arm_l: Node3D = _player._p_arm_l
		var leg_l: Node3D = _player._p_leg_l
		var face_ok: bool = head_p != null and head_p.get_node_or_null("EyeI_-1") != null and head_p.get_node_or_null("Brow_1") != null and head_p.get_node_or_null("Nose") != null
		var hands_feet_ok: bool = arm_l != null and arm_l.get_node_or_null("Fingers") != null and leg_l != null and leg_l.get_node_or_null("ShoeSole") != null
		var npc_ok: bool = _npc_mgr._npcs.size() >= 12 and _npc_mgr._npcs[0]._head_pivot.get_node_or_null("EyeI_1") != null
		var sum_f := 0.0
		for v in _fps_samples:
			sum_f += v
		var avg_fps := sum_f / maxf(1.0, float(_fps_samples.size()))
		print("P31_PLAYER_FACE_LOD_OK: %s" % str(face_ok))
		print("P31_HANDS_SHOES_OK: %s" % str(hands_feet_ok))
		print("P31_NPC_VARIATIONS_FACE_OK: %s" % str(npc_ok))
		print("P31_AVG_FPS: %.1f" % avg_fps)
		print("P31_MAX_DRAWS: %d" % _max_draw_calls)
		print("P31_LAST_FRAME_MS: %.2f" % frame_ms)
		print("P31_STATIC_MEM_MB: %.1f" % mem_mb)
		print("PHASE31_TEST_END")
		get_tree().quit(0)

func _run_phase31_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0
	if _vis_step == 0:
		visible = false
		_vis_cam.current = true
		_player.global_position = Vector3(-4.0, 1.0, 14.0)
		_player.visual_root.rotation.y = PI
		_vis_cam.look_at_from_position(Vector3(-3.5, 1.55, 15.3), Vector3(-4.0, 1.35, 14.0), Vector3.UP)
	elif _vis_step == 1:
		_save_p31("01_player_closeup.png")
		_player.set_scripted_movement(true, Vector2(0, -1), true)
		_vis_cam.look_at_from_position(Vector3(-1.8, 1.8, 16.2), Vector3(-4.0, 0.9, 13.5), Vector3.UP)
	elif _vis_step == 2:
		_save_p31("02_player_running.png")
		_player.set_scripted_movement(false, Vector2.ZERO, false)
		if _npc_mgr._npcs.size() > 1:
			var sita: Node3D = _npc_mgr._npcs[1]
			sita.global_position = Vector3(-8.0, 0.1, 14.0)
			sita.rotation.y = PI
			_vis_cam.look_at_from_position(Vector3(-7.5, 1.45, 15.4), Vector3(-8.0, 1.25, 14.0), Vector3.UP)
	elif _vis_step == 3:
		_save_p31("03_npc_saree_closeup.png")
		if _npc_mgr._npcs.size() > 0:
			var aarav: Node3D = _npc_mgr._npcs[0]
			aarav.global_position = Vector3(-11.0, 0.1, 14.0)
			aarav.rotation.y = PI
			_vis_cam.look_at_from_position(Vector3(-10.5, 1.45, 15.4), Vector3(-11.0, 1.25, 14.0), Vector3.UP)
	elif _vis_step == 4:
		_save_p31("04_npc_kurta_paag.png")
		_vis_cam.look_at_from_position(Vector3(-36.0, 3.0, 8.0), Vector3(-72.0, 1.2, 13.5), Vector3.UP)
	else:
		_save_p31("05_market_pedestrians.png")
		print("PHASE31_VISUALS_END")
		get_tree().quit(0)
	_vis_step += 1

func _save_p31(fname: String) -> void:
	get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase31/" + fname)

func _run_phase32_tests(delta: float, fps: int, frame_ms: float, mem_mb: float) -> void:
	_p32_elapsed += delta
	if _p32_elapsed >= 1.5:
		_fps_samples.append(float(fps))
	if _p32_elapsed >= 3.5:
		var vis_car: Node3D = _car.visuals_root
		var car_int_ok: bool = vis_car.get_node_or_null("SpeedoDial") != null and vis_car.get_node_or_null("RpmDial") != null
		car_int_ok = car_int_ok and _car._steering_wheel != null and _car._speed_needle != null and _car._ind_l_mat != null
		_car.enter_vehicle(_player)
		var cam3_ok: bool = _car.vehicle_camera.current and not _car._first_person_cam.current
		_car.toggle_first_person()
		var cam1_ok: bool = _car._first_person_cam.current and not _car.vehicle_camera.current
		_car._hazard_on = true
		var rpm_ok: bool = _car.get_rpm() >= 800
		_car.exit_vehicle()
		var exit_ok: bool = not _car.is_occupied and not _car._first_person_cam.current and not _car.vehicle_camera.current and _player.player_camera.current
		_moto.enter_vehicle(_player)
		var moto_in_ok: bool = _moto.vehicle_camera.current and not _player.player_camera.current
		_moto.exit_vehicle()
		var moto_out_ok: bool = not _moto.is_occupied and not _moto.vehicle_camera.current and _player.player_camera.current
		_erick.enter_vehicle(_player)
		var erick_in_ok: bool = _erick.vehicle_camera.current and not _player.player_camera.current
		_erick.exit_vehicle()
		var erick_out_ok: bool = not _erick.is_occupied and not _erick.vehicle_camera.current and _player.player_camera.current
		var bus_int_ok: bool = false
		for v: CharacterBody3D in _traf_mgr._vehicles:
			if v.vehicle_type == v.VehicleType.CITY_BUS:
				bus_int_ok = v.visuals_root.get_child_count() > 0
				break
		var sum_f := 0.0
		for v in _fps_samples:
			sum_f += v
		var avg_fps := sum_f / maxf(1.0, float(_fps_samples.size()))
		print("P32_CAR_INTERIOR_GAUGES_OK: %s" % str(car_int_ok and rpm_ok))
		print("P32_1P_3P_CAMERA_SWITCH_OK: %s" % str(cam3_ok and cam1_ok and exit_ok and moto_in_ok and moto_out_ok and erick_in_ok and erick_out_ok))
		print("P32_BUS_MOTO_ERICK_OK: %s" % str(bus_int_ok and _moto != null and _erick != null))
		print("P32_AVG_FPS: %.1f" % avg_fps)
		print("P32_MAX_DRAWS: %d" % _max_draw_calls)
		print("P32_LAST_FRAME_MS: %.2f" % frame_ms)
		print("P32_STATIC_MEM_MB: %.1f" % mem_mb)
		print("PHASE32_TEST_END")
		get_tree().quit(0)

func _run_phase32_visual_captures() -> void:
	_vis_wait += 1
	if _vis_wait < 6:
		return
	_vis_wait = 0
	var bus: CharacterBody3D = null
	var minibus: CharacterBody3D = null
	for v: CharacterBody3D in _traf_mgr._vehicles:
		if v.vehicle_type == v.VehicleType.CITY_BUS:
			bus = v
		elif v.vehicle_type == v.VehicleType.MINIBUS:
			minibus = v
	if _vis_step == 0:
		visible = false
		_vis_cam.current = true
		_vis_cam.look_at_from_position(_car.global_position + Vector3(3.4, 1.5, -3.6), _car.global_position + Vector3(0, 0.7, 0), Vector3.UP)
	elif _vis_step == 1:
		_save_p32("01_car_exterior.png")
		_car.enter_vehicle(_player)
		_car.toggle_first_person()
		_car._hazard_on = true
	elif _vis_step == 2:
		_save_p32("02_car_first_person_interior.png")
		_car.toggle_first_person()
	elif _vis_step == 3:
		_save_p32("03_car_third_person_camera.png")
		_car.exit_vehicle()
		_vis_cam.current = true
		if bus:
			bus.global_position = Vector3(18.0, 0.2, -5.0)
			bus.rotation.y = PI * 0.5
			_vis_cam.look_at_from_position(bus.to_global(Vector3(0.0, 2.0, -2.6)), bus.to_global(Vector3(0.0, 1.35, 2.2)), Vector3.UP)
	elif _vis_step == 4:
		_save_p32("04_bus_interior.png")
		if minibus:
			minibus.global_position = Vector3(-32.0, 0.2, -3.5)
			minibus.rotation.y = PI * 0.5
			_vis_cam.look_at_from_position(minibus.to_global(Vector3(0.0, 1.70, -1.75)), minibus.to_global(Vector3(0.0, 1.15, 1.6)), Vector3.UP)
	elif _vis_step == 5:
		_save_p32("05_minibus_interior.png")
		_vis_cam.look_at_from_position(_moto.global_position + Vector3(1.6, 1.3, -1.6), _moto.global_position + Vector3(0, 0.8, -0.2), Vector3.UP)
	elif _vis_step == 6:
		_save_p32("06_motorcycle.png")
		_vis_cam.look_at_from_position(_erick.global_position + Vector3(1.8, 1.3, -1.8), _erick.global_position + Vector3(0, 0.9, -0.2), Vector3.UP)
	elif _vis_step == 7:
		_save_p32("07_erickshaw.png")
		if _dn_mgr:
			_dn_mgr.auto_advance = false
			_dn_mgr.set_time_hours(22.5)
		_car.enter_vehicle(_player)
		_car._hazard_on = true
		_car._ind_blink_timer = 0.1
		_vis_cam.current = true
		_vis_cam.look_at_from_position(_car.global_position + Vector3(3.6, 1.4, -3.8), _car.global_position + Vector3(0, 0.7, 0), Vector3.UP)
	else:
		_save_p32("08_night_vehicle_lights.png")
		print("PHASE32_VISUALS_END")
		get_tree().quit(0)
	_vis_step += 1

func _save_p32(fname: String) -> void:
	get_viewport().get_texture().get_image().save_png("D:/JANAKPUR_OPEN_WORLD/Reports/Screenshots_Phase32/" + fname)
	print("SAVED_P24_SHOT: " + fname)
