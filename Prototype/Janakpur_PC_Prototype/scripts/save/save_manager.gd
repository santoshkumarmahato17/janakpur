extends Node
## Persistent JSON Save/Load Manager using user://saves/ with atomic writes,
## previous-save backup (.bak), schema/version validation, and mission/vehicle safety.

signal save_status_changed(success: bool, message: String)

const SaveData := preload("res://scripts/save/save_data.gd")
const SAVE_DIR := "user://saves/"

var active_slot: int = 1
var has_pending_load: bool = false
var pending_load_data: Dictionary = {}
var last_error: String = ""

func _ready() -> void:
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)

func get_slot_path(slot: int = 1) -> String:
	return "%sslot_%d.json" % [SAVE_DIR, clampi(slot, 1, 3)]

func has_valid_save(slot: int = 1) -> bool:
	var res := read_save_file(get_slot_path(slot))
	return res["ok"]

func get_slot_metadata(slot: int = 1) -> Dictionary:
	var path := get_slot_path(slot)
	var res := read_save_file(path)
	if not res["ok"]:
		return {"exists": FileAccess.file_exists(path), "valid": false, "error": res["error"]}
	var d: Dictionary = res["data"]
	var m_dict: Dictionary = d.get("missions", {})
	var comp: Array = m_dict.get("completed", [])
	return {
		"exists": true,
		"valid": true,
		"timestamp": String(d.get("timestamp", "Unknown")),
		"score": int(d.get("score", 0)),
		"time_hours": float(d.get("time_hours", 10.5)),
		"weather": int(d.get("weather", 0)),
		"completed_count": comp.size(),
		"error": ""
	}

func collect_world_state(world: Node) -> Dictionary:
	var player := world.get_node_or_null("Player")
	var mission_mgr := world.get_node_or_null("MissionManager")
	var dn_mgr := world.get_node_or_null("DayNightManager")
	var w_mgr := world.get_node_or_null("WeatherManager")

	var p_pos := Vector3(0, 1.0, 18)
	var p_yaw := 0.0
	var in_veh := false
	var veh_name := ""
	var veh_pos := Vector3.ZERO
	var veh_yaw := 0.0

	if player:
		if player.in_vehicle and player.current_vehicle and is_instance_valid(player.current_vehicle):
			var v: Node3D = player.current_vehicle
			in_veh = true
			veh_name = v.name
			veh_pos = v.global_position
			veh_yaw = v.rotation.y
			p_pos = Vector3(v.global_position.x + 2.2, 0.8, v.global_position.z)
			p_yaw = v.rotation.y
		else:
			p_pos = player.global_position
			p_yaw = player.visual_root.rotation.y if player.visual_root else player.rotation.y
			var interior_mgr := world.get_node_or_null("BuildingInteriorManager")
			if interior_mgr and interior_mgr.has_method("is_inside_interior") and interior_mgr.is_inside_interior():
				p_pos = interior_mgr.exterior_exit_pos
			var rail_mgr := world.get_node_or_null("RailwayManager")
			if rail_mgr and rail_mgr.has_method("is_player_on_train") and rail_mgr.is_player_on_train():
				p_pos = Vector3(120.0, 1.35, -240.5)
			var bus_mgr := world.get_node_or_null("BusStopManager")
			if bus_mgr and bus_mgr.has_method("is_player_on_bus") and bus_mgr.is_player_on_bus():
				p_pos = Vector3(18.0, 1.0, -10.5)

	var completed_ids: Array = []
	var available_ids: Array = []
	var reward_ids: Array = []
	var active_id := ""
	var active_obj_idx := -1
	var score := 0

	if mission_mgr:
		score = mission_mgr.total_score
		for m_id: String in mission_mgr.missions.keys():
			var m = mission_mgr.missions[m_id]
			if m.completion_count > 0 or m.status == 3: # COMPLETED
				completed_ids.append(m_id)
			if m.reward_granted:
				reward_ids.append(m_id)
			if m.status == 1: # AVAILABLE
				available_ids.append(m_id)
		if mission_mgr.active_mission:
			active_id = mission_mgr.active_mission.mission_id
			active_obj_idx = mission_mgr.active_objective_index

	return {
		"version": SaveData.SAVE_VERSION,
		"timestamp": Time.get_datetime_string_from_system(false, true),
		"player_pos": [p_pos.x, p_pos.y, p_pos.z],
		"player_yaw": p_yaw,
		"in_vehicle": in_veh,
		"vehicle_name": veh_name,
		"vehicle_pos": [veh_pos.x, veh_pos.y, veh_pos.z],
		"vehicle_yaw": veh_yaw,
		"score": score,
		"currency": CurrencyManager.balance if get_node_or_null("/root/CurrencyManager") else 500,
		"inventory": InventoryManager.serialize() if get_node_or_null("/root/InventoryManager") else [],
		"time_hours": dn_mgr.time_of_day_hours if dn_mgr else 10.5,
		"weather": int(w_mgr.current_weather) if w_mgr else 0,
		"missions": {
			"completed": completed_ids,
			"available": available_ids,
			"reward_granted": reward_ids,
			"active_id": active_id,
			"active_objective_index": active_obj_idx
		}
	}

func save_game(world: Node, slot: int = 1) -> bool:
	if world == null:
		save_status_changed.emit(false, "No active world to save.")
		return false
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)
	var data := collect_world_state(world)
	var check := SaveData.validate_save_dict(data)
	if not check["ok"]:
		last_error = check["error"]
		save_status_changed.emit(false, "Save validation failed: " + last_error)
		return false

	var path := get_slot_path(slot)
	var tmp_path := path + ".tmp"
	var bak_path := path + ".bak"
	var json_str := JSON.stringify(data, "\t")

	var f := FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		last_error = "Cannot write temporary save file."
		save_status_changed.emit(false, last_error)
		return false
	f.store_string(json_str)
	f.close()

	# Verify temp file reads back cleanly before touching live save
	var verify := read_save_file(tmp_path)
	if not verify["ok"]:
		last_error = "Save verification failed: " + verify["error"]
		save_status_changed.emit(false, last_error)
		return false

	if FileAccess.file_exists(path):
		var old_ok: bool = bool(read_save_file(path)["ok"])
		if old_ok:
			DirAccess.copy_absolute(ProjectSettings.globalize_path(path), ProjectSettings.globalize_path(bak_path))

	var err := DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp_path), ProjectSettings.globalize_path(path))
	if err != OK:
		last_error = "Failed to finalize save file."
		save_status_changed.emit(false, last_error)
		return false

	active_slot = slot
	last_error = ""
	save_status_changed.emit(true, "Game saved to Slot %d." % slot)
	return true

func read_save_file(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {"ok": false, "error": "Save file not found.", "data": {}}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {"ok": false, "error": "Unable to open save file.", "data": {}}
	var txt := f.get_as_text()
	f.close()

	var json := JSON.new()
	var err := json.parse(txt)
	if err != OK:
		return {"ok": false, "error": "Corrupted JSON in save file.", "data": {}}

	var val := SaveData.validate_save_dict(json.data)
	if not val["ok"]:
		return {"ok": false, "error": val["error"], "data": {}}
	return {"ok": true, "error": "", "data": json.data as Dictionary}

func load_game_data(slot: int = 1) -> Dictionary:
	var path := get_slot_path(slot)
	var res := read_save_file(path)
	if res["ok"]:
		last_error = ""
		return res
	# Attempt automatic fallback to .bak if primary save is corrupted
	var bak_res := read_save_file(path + ".bak")
	if bak_res["ok"]:
		last_error = ""
		return bak_res
	last_error = String(res["error"])
	return res

func apply_world_state(world: Node, data: Dictionary) -> bool:
	if world == null:
		return false
	var val := SaveData.validate_save_dict(data)
	if not val["ok"]:
		last_error = val["error"]
		save_status_changed.emit(false, last_error)
		return false

	var player := world.get_node_or_null("Player")
	var mission_mgr := world.get_node_or_null("MissionManager")
	var dn_mgr := world.get_node_or_null("DayNightManager")
	var w_mgr := world.get_node_or_null("WeatherManager")

	if player:
		if player.in_vehicle and player.current_vehicle and is_instance_valid(player.current_vehicle):
			player.current_vehicle.exit_vehicle()
		var arr: Array = data["player_pos"]
		var p_pos := Vector3(float(arr[0]), maxf(0.5, float(arr[1])), float(arr[2]))
		player.global_position = p_pos
		player.velocity = Vector3.ZERO
		if player.visual_root:
			player.visual_root.rotation.y = float(data["player_yaw"])

	if bool(data.get("in_vehicle", false)):
		var v_name := String(data.get("vehicle_name", ""))
		var veh := world.get_node_or_null(v_name)
		var v_arr: Array = data.get("vehicle_pos", [0, 0.35, 0])
		if veh and v_arr.size() == 3:
			veh.global_position = Vector3(float(v_arr[0]), maxf(0.2, float(v_arr[1])), float(v_arr[2]))
			veh.rotation.y = float(data.get("vehicle_yaw", 0.0))

	if dn_mgr:
		dn_mgr.set_time_hours(float(data["time_hours"]))
	if w_mgr:
		w_mgr.set_weather(clampi(int(data["weather"]), 0, 3), true)

	if mission_mgr:
		var m_block: Dictionary = data["missions"]
		mission_mgr.active_mission = null
		mission_mgr.active_objective_index = -1
		mission_mgr.total_score = maxi(0, int(data["score"]))

		var completed: Array = m_block.get("completed", [])
		var reward_ids: Array = m_block.get("reward_granted", [])
		for m_id: String in mission_mgr.missions.keys():
			var m = mission_mgr.missions[m_id]
			m.reset_for_restart()
			if m_id in completed:
				m.status = 3 # COMPLETED
				m.completion_count = maxi(1, m.completion_count)
			if m_id in reward_ids:
				m.reward_granted = true

		var active_id := String(m_block.get("active_id", ""))
		var obj_idx := int(m_block.get("active_objective_index", 0))
		if active_id != "" and mission_mgr.missions.has(active_id):
			var am = mission_mgr.missions[active_id]
			am.status = 2 # ACTIVE
			mission_mgr.active_mission = am
			mission_mgr.active_objective_index = clampi(obj_idx, 0, maxi(0, am.objectives.size() - 1))
			for i in range(mission_mgr.active_objective_index):
				am.objectives[i].current_count = am.objectives[i].required_count
				am.objectives[i].is_completed = true
			mission_mgr.mission_started.emit(am)
			mission_mgr._emit_current_objective()
		elif mission_mgr._hud and mission_mgr._hud.has_method("_update_score"):
			mission_mgr._hud._update_score(mission_mgr.total_score)
		mission_mgr._update_marker_for_current_state()

	if get_node_or_null("/root/CurrencyManager") and data.has("currency"):
		CurrencyManager.set_balance(int(data["currency"]))
	if get_node_or_null("/root/InventoryManager") and data.has("inventory"):
		InventoryManager.deserialize(data["inventory"])

	save_status_changed.emit(true, "Game loaded from Slot %d." % active_slot)
	return true

func load_game_into_world(world: Node, slot: int = 1) -> bool:
	var res := load_game_data(slot)
	if not res["ok"]:
		save_status_changed.emit(false, String(res["error"]))
		return false
	active_slot = slot
	return apply_world_state(world, res["data"])

func start_new_game() -> void:
	has_pending_load = false
	pending_load_data = {}
	if get_node_or_null("/root/CurrencyManager"):
		CurrencyManager.reset_balance()
	if get_node_or_null("/root/InventoryManager"):
		InventoryManager.reset_inventory()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_test.tscn")

func continue_game(slot: int = 1) -> bool:
	var res := load_game_data(slot)
	if not res["ok"]:
		return false
	active_slot = slot
	pending_load_data = res["data"]
	has_pending_load = true
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_test.tscn")
	return true
