extends Node3D
## Reusable Open-World Mission & Objective Manager (Phase 16).
## Enforces 1 active main mission at a time, event-driven HUD signals,
## lightweight distance-checked triggers, and modular future mission support.

signal mission_available(mission: MissionData)
signal mission_started(mission: MissionData)
signal objective_updated(mission: MissionData, objective: MissionObjective, obj_index: int, total_objs: int)
signal objective_completed(mission: MissionData, objective: MissionObjective)
signal mission_completed(mission: MissionData, reward_score: int)
signal mission_failed(mission: MissionData, reason: String)
signal mission_cancelled(mission: MissionData)
signal notification_requested(title: String, body: String, color: Color)

@export var check_interval: float = 0.2

const MissionData := preload("res://scripts/missions/mission_data.gd")
const MissionObjective := preload("res://scripts/missions/mission_objective.gd")
const MissionTriggerScript := preload("res://scripts/missions/mission_trigger.gd")

var missions: Dictionary = {}
var active_mission: MissionData = null
var active_objective_index: int = -1
var total_score: int = 0
var awaiting_accept_npc: String = ""

var _player: CharacterBody3D = null
var _npc_mgr: Node3D = null
var _marker: Node3D = null
var _hud: Control = null
var _check_timer: float = 0.0

func _ready() -> void:
	_player = get_node_or_null("../Player")
	_npc_mgr = get_node_or_null("../NPCManager")
	_hud = get_node_or_null("../BenchmarkHUD/MissionHUD")

	_marker = MissionTriggerScript.new()
	_marker.name = "ObjectiveMarker"
	add_child(_marker)

	_register_default_missions()
	call_deferred("_post_ready_bind")

func _post_ready_bind() -> void:
	_link_npc_targets()
	if _hud == null:
		_hud = get_node_or_null("../BenchmarkHUD/MissionHUD")
	if _hud and _hud.has_method("bind_mission_manager"):
		_hud.bind_mission_manager(self)

	var first := get_mission("helpful_neighbour")
	if first and first.status == MissionData.MissionStatus.AVAILABLE:
		mission_available.emit(first)
		_update_marker_for_current_state()

func _register_default_missions() -> void:
	var m := MissionData.new()
	m.mission_id = "helpful_neighbour"
	m.title = "A Helpful Neighbour"
	m.description = "Deliver Deepak's parcel to Kavita on Residential Street."
	m.giver_npc_name = "Deepak"
	m.offer_dialogue = "Namaste! Could you deliver this parcel to Kavita on Residential Street? [Press E to Accept]"
	m.reward_score = 250
	m.reward_label = "+250 Score"
	m.area_center = Vector3(-40.0, 0.0, 20.0)
	m.max_area_radius = 450.0
	m.status = MissionData.MissionStatus.AVAILABLE

	m.objectives = [
		MissionObjective.new(
			"talk_deepak",
			"Talk to Deepak at Janak Chowk stall",
			MissionObjective.ObjectiveType.TALK_TO_NPC,
			Vector3(-24.0, 0.1, 12.2), 3.0, "Deepak"
		),
		MissionObjective.new(
			"collect_package",
			"Collect the package beside Deepak's stall",
			MissionObjective.ObjectiveType.COLLECT_ITEM,
			Vector3(-21.5, 0.1, 13.5), 2.4
		),
		MissionObjective.new(
			"go_to_kavita",
			"Travel to Kavita on Residential Street",
			MissionObjective.ObjectiveType.GO_TO_LOCATION,
			Vector3(-125.0, 0.1, 52.0), 12.0, "Kavita"
		),
		MissionObjective.new(
			"deliver_kavita",
			"Deliver the package to Kavita (Press E)",
			MissionObjective.ObjectiveType.DELIVER_TO_NPC,
			Vector3(-125.0, 0.1, 52.0), 3.2, "Kavita"
		)
	]
	missions[m.mission_id] = m

func _link_npc_targets() -> void:
	if _npc_mgr == null:
		return
	var deepak := _find_npc_by_name("Deepak")
	var kavita := _find_npc_by_name("Kavita")
	var m := get_mission("helpful_neighbour")
	if m == null:
		return
	for obj: MissionObjective in m.objectives:
		if obj.target_npc_name == "Deepak" and deepak:
			obj.target_node = deepak
		elif obj.target_npc_name == "Kavita" and kavita:
			obj.target_node = kavita

func _find_npc_by_name(d_name: String) -> Node3D:
	if _npc_mgr == null:
		return null
	for n: Node3D in _npc_mgr._npcs:
		if is_instance_valid(n) and n.npc_display_name == d_name:
			return n
	return null

func get_mission(mission_id: String) -> MissionData:
	return missions.get(mission_id, null) as MissionData

func get_current_objective() -> MissionObjective:
	if active_mission == null or active_objective_index < 0 or active_objective_index >= active_mission.objectives.size():
		return null
	return active_mission.objectives[active_objective_index]

func start_mission(mission_id: String) -> bool:
	if active_mission != null:
		return false # Prevent duplicate or overlapping active missions
	var m := get_mission(mission_id)
	if m == null:
		return false
	if m.status != MissionData.MissionStatus.AVAILABLE:
		return false

	m.reset_for_restart()
	m.status = MissionData.MissionStatus.ACTIVE
	active_mission = m
	# Objective 0 (Talk & Accept) is fulfilled upon accepting; start at index 1 if offered by giver
	active_objective_index = 0
	mission_started.emit(m)
	notification_requested.emit("MISSION STARTED", m.title, Color(1.0, 0.84, 0.28))
	_emit_current_objective()
	_update_marker_for_current_state()
	return true

func accept_mission_from_npc(npc_name: String) -> bool:
	if active_mission != null:
		return false
	for m: MissionData in missions.values():
		if m.giver_npc_name == npc_name and (m.status == MissionData.MissionStatus.AVAILABLE or m.status == MissionData.MissionStatus.CANCELLED or m.status == MissionData.MissionStatus.FAILED):
			if m.status != MissionData.MissionStatus.AVAILABLE:
				m.reset_for_restart()
			if start_mission(m.mission_id):
				# Complete initial TALK_TO_NPC objective immediately on acceptance
				var obj := get_current_objective()
				if obj and obj.objective_type == MissionObjective.ObjectiveType.TALK_TO_NPC and obj.target_npc_name == npc_name:
					_complete_current_objective(false)
				awaiting_accept_npc = ""
				return true
	return false

func get_npc_mission_offer(npc_name: String) -> String:
	if active_mission != null:
		return ""
	for m: MissionData in missions.values():
		if m.giver_npc_name == npc_name and (m.status == MissionData.MissionStatus.AVAILABLE or m.status == MissionData.MissionStatus.CANCELLED or m.status == MissionData.MissionStatus.FAILED):
			awaiting_accept_npc = npc_name
			return m.offer_dialogue
	return ""

func handle_npc_interaction(npc_name: String) -> String:
	if active_mission == null:
		return get_npc_mission_offer(npc_name)

	var obj := get_current_objective()
	if obj and obj.objective_type == MissionObjective.ObjectiveType.DELIVER_TO_NPC and obj.target_npc_name == npc_name:
		var inv := get_node_or_null("/root/InventoryManager")
		if inv and not inv.has_item("deepak_parcel", 1):
			return "You don't have Deepak's parcel yet! Pick it up near his stall first."
		if inv:
			inv.remove_item("deepak_parcel", 1)
		_complete_current_objective(true)
		return "Thank you so much for delivering Deepak's parcel! Here is a small reward for your help."
	return ""

func try_collect_nearby_package() -> bool:
	if active_mission == null or _player == null or _player.in_vehicle:
		return false
	var obj := get_current_objective()
	if obj == null or obj.objective_type != MissionObjective.ObjectiveType.COLLECT_ITEM:
		return false
	if _player.global_position.distance_to(obj.get_effective_position()) <= obj.trigger_radius + 0.6:
		_complete_current_objective(true)
		return true
	return false

func is_near_package(pos: Vector3) -> bool:
	if active_mission == null:
		return false
	var obj := get_current_objective()
	if obj == null or obj.objective_type != MissionObjective.ObjectiveType.COLLECT_ITEM:
		return false
	return pos.distance_to(obj.get_effective_position()) <= obj.trigger_radius + 0.6

func cancel_active_mission() -> bool:
	if active_mission == null:
		return false
	var m := active_mission
	m.status = MissionData.MissionStatus.CANCELLED
	active_mission = null
	active_objective_index = -1
	awaiting_accept_npc = ""
	var inv := get_node_or_null("/root/InventoryManager")
	if inv and inv.has_item("deepak_parcel", 1):
		inv.remove_item("deepak_parcel", 1)
	mission_cancelled.emit(m)
	notification_requested.emit("MISSION CANCELLED", m.title, Color(0.85, 0.62, 0.25))
	_update_marker_for_current_state()
	return true

func fail_active_mission(reason: String = "Mission failed.") -> bool:
	if active_mission == null:
		return false
	var m := active_mission
	m.status = MissionData.MissionStatus.FAILED
	active_mission = null
	active_objective_index = -1
	awaiting_accept_npc = ""
	mission_failed.emit(m, reason)
	notification_requested.emit("MISSION FAILED", reason, Color(0.95, 0.28, 0.28))
	_update_marker_for_current_state()
	return true

func restart_mission(mission_id: String) -> bool:
	if active_mission != null:
		cancel_active_mission()
	var m := get_mission(mission_id)
	if m == null:
		return false
	m.reset_for_restart()
	mission_available.emit(m)
	_update_marker_for_current_state()
	return start_mission(mission_id)

func _complete_current_objective(show_banner: bool) -> void:
	if active_mission == null:
		return
	var obj := get_current_objective()
	if obj == null or obj.is_completed:
		return
	if obj.objective_type == MissionObjective.ObjectiveType.COLLECT_ITEM:
		var inv := get_node_or_null("/root/InventoryManager")
		if inv:
			inv.add_item("deepak_parcel", 1)
	obj.current_count = obj.required_count
	obj.is_completed = true
	objective_completed.emit(active_mission, obj)
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx_2d("mission_chime", -10.0)

	active_objective_index += 1
	if active_objective_index >= active_mission.objectives.size():
		_finish_active_mission()
	else:
		if show_banner:
			var next_obj := get_current_objective()
			notification_requested.emit("OBJECTIVE COMPLETE", next_obj.description, Color(0.45, 0.92, 0.55))
		_emit_current_objective()
		_update_marker_for_current_state()

func _finish_active_mission() -> void:
	if active_mission == null:
		return
	var m := active_mission
	if m.status == MissionData.MissionStatus.COMPLETED or m.reward_granted:
		return
	m.status = MissionData.MissionStatus.COMPLETED
	m.reward_granted = true
	m.completion_count += 1
	total_score += m.reward_score
	var cur := get_node_or_null("/root/CurrencyManager")
	if cur:
		cur.add_currency(m.reward_score)
	active_mission = null
	active_objective_index = -1
	mission_completed.emit(m, m.reward_score)
	notification_requested.emit("MISSION PASSED!", "%s  (+%d Score)" % [m.title, m.reward_score], Color(1.0, 0.85, 0.22))
	_update_marker_for_current_state()

func _emit_current_objective() -> void:
	var obj := get_current_objective()
	if active_mission and obj:
		objective_updated.emit(active_mission, obj, active_objective_index, active_mission.objectives.size())

func _update_marker_for_current_state() -> void:
	if _marker == null:
		return
	if active_mission == null:
		var avail := get_mission("helpful_neighbour")
		if avail and avail.status == MissionData.MissionStatus.AVAILABLE and avail.objectives.size() > 0:
			var first_obj := avail.objectives[0]
			_marker.global_position = first_obj.get_effective_position()
			_marker.set_marker_visible(true, false, true)
		else:
			_marker.set_marker_visible(false, false, false)
		return

	var obj := get_current_objective()
	if obj == null:
		_marker.set_marker_visible(false, false, false)
		return

	_marker.global_position = obj.get_effective_position()
	var is_pkg := (obj.objective_type == MissionObjective.ObjectiveType.COLLECT_ITEM)
	var is_npc := (obj.objective_type == MissionObjective.ObjectiveType.TALK_TO_NPC or obj.objective_type == MissionObjective.ObjectiveType.DELIVER_TO_NPC or obj.objective_type == MissionObjective.ObjectiveType.GO_TO_LOCATION)
	_marker.set_marker_visible(true, is_pkg, is_npc)

func _process(delta: float) -> void:
	_check_timer += delta
	if _check_timer < check_interval or _player == null:
		return
	_check_timer = 0.0

	if active_mission == null:
		var avail := get_mission("helpful_neighbour")
		if avail and avail.status == MissionData.MissionStatus.AVAILABLE and avail.objectives.size() > 0 and _marker.visible:
			_marker.global_position = avail.objectives[0].get_effective_position()
		return

	# Check mission boundary if configured
	if active_mission.max_area_radius > 0.0:
		if _player.global_position.distance_to(active_mission.area_center) > active_mission.max_area_radius:
			fail_active_mission("You left the Janakpur mission area.")
			return

	var obj := get_current_objective()
	if obj == null:
		return

	var target_pos := obj.get_effective_position()
	_marker.global_position = target_pos
	var dist := _player.global_position.distance_to(target_pos)

	if obj.objective_type == MissionObjective.ObjectiveType.COLLECT_ITEM and not _player.in_vehicle:
		if dist <= obj.trigger_radius:
			_complete_current_objective(true)
	elif obj.objective_type == MissionObjective.ObjectiveType.GO_TO_LOCATION:
		if dist <= obj.trigger_radius:
			_complete_current_objective(true)
