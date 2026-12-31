extends Node3D
## Centralized Police & Emergency Response Manager (Phase 15).
## Spawns 2 Police Cars, 1 Police Motorcycle, 1 Ambulance, 1 Fire Truck,
## and 3 Police Officer NPCs across Janakpur patrol zones.

const POLICE_VEH_SCENE := preload("res://scenes/police_vehicle.tscn")
const PoliceVehScript := preload("res://scripts/police_vehicle.gd")
const NPC_SCENE := preload("res://scenes/pedestrian_npc.tscn")
const NPCMeshBuilder := preload("res://scripts/npc_mesh_builder.gd")

@export var max_active_emergency_units: int = 5

var _units: Array[CharacterBody3D] = []
var _officers: Array[CharacterBody3D] = []
var _wanted_mgr: Node3D = null
var _traf_mgr: Node3D = null
var _player: Node3D = null
var _uniform_top_mat: StandardMaterial3D
var _uniform_bot_mat: StandardMaterial3D
var _check_timer: float = 0.0
var _last_dispatched_wl: int = 0
var _last_dispatched_pos: Vector3 = Vector3.ZERO

func _ready() -> void:
	_wanted_mgr = get_node_or_null("../WantedManager")
	_traf_mgr = get_node_or_null("../TrafficManager")
	_player = get_node_or_null("../Player")
	_init_uniform_materials()
	_spawn_police_and_emergency_units()
	_spawn_police_officers()

func _init_uniform_materials() -> void:
	_uniform_top_mat = StandardMaterial3D.new()
	_uniform_top_mat.albedo_color = Color(0.18, 0.28, 0.48)
	_uniform_top_mat.roughness = 0.85
	_uniform_bot_mat = StandardMaterial3D.new()
	_uniform_bot_mat.albedo_color = Color(0.12, 0.17, 0.28)
	_uniform_bot_mat.roughness = 0.88

func _spawn_police_and_emergency_units() -> void:
	var sigs: Array[Node3D] = _traf_mgr._signals if _traf_mgr else []

	# Route A: Main Avenue patrol
	var route_main := PackedVector3Array([
		Vector3(-190, 0.1, -3.5), Vector3(-135, 0.1, -3.5),
		Vector3(-14, 0.1, -3.5), Vector3(45, 0.1, -3.5),
		Vector3(180, 0.1, -3.5), Vector3(180, 0.1, 3.5),
		Vector3(45, 0.1, 3.5), Vector3(-135, 0.1, 3.5)
	])
	# Route B: Janak Chowk / Pond patrol
	var route_pond := PackedVector3Array([
		Vector3(45, 0.1, 40), Vector3(260, 0.1, 40),
		Vector3(260, 0.1, 215), Vector3(45, 0.1, 215)
	])

	var specs := [
		["PoliceCar_01", PoliceVehScript.EmergencyType.POLICE_CAR, route_main, 2, false],
		["PoliceCar_02", PoliceVehScript.EmergencyType.POLICE_CAR, PackedVector3Array([Vector3(-148, 0.1, 20)]), 0, true],
		["PoliceMoto_01", PoliceVehScript.EmergencyType.POLICE_MOTO, route_pond, 0, false],
		["Ambulance_01", PoliceVehScript.EmergencyType.AMBULANCE, PackedVector3Array([Vector3(-162, 0.1, 20)]), 0, true],
		["FireTruck_01", PoliceVehScript.EmergencyType.FIRE_TRUCK, PackedVector3Array([Vector3(55, 0.1, 36)]), 0, true]
	]

	var count := clampi(max_active_emergency_units, 1, specs.size())
	for i in count:
		var sp: Array = specs[i]
		var u := POLICE_VEH_SCENE.instantiate() as CharacterBody3D
		u.name = String(sp[0])
		add_child(u)
		u.configure_unit(u.name, int(sp[1]), bool(sp[4]))
		u.assign_patrol(sp[2] as PackedVector3Array, int(sp[3]), sigs, _wanted_mgr, _player)
		_units.append(u)

func _spawn_police_officers() -> void:
	var officer_routes := [
		["Officer Sharma", PackedVector3Array([Vector3(-155, 0.1, 25.0)]), true],
		["Officer Thapa", PackedVector3Array([Vector3(-14, 0.15, -9.0), Vector3(14, 0.15, -9.0)]), false],
		["Officer Yadav", PackedVector3Array([Vector3(-165, 0.1, -22.0), Vector3(-165, 0.1, -45.0)]), false]
	]
	var lines: Array[String] = [
		"Namaste! Drive safely and follow the signals at Janak Chowk.",
		"The Janakpur Police Chowki is just southwest along Main Avenue."
	]

	for i in officer_routes.size():
		var or_data: Array = officer_routes[i]
		var off := NPC_SCENE.instantiate() as CharacterBody3D
		off.name = "PoliceOfficer_%02d" % (i + 1)
		add_child(off)
		off.configure_character(
			off.name, String(or_data[0]), lines, 1.0,
			NPCMeshBuilder.ClothingStyle.POLICE_OFFICER, 0, i % 3,
			_uniform_top_mat, _uniform_bot_mat, false, false
		)
		off.assign_route(or_data[1] as PackedVector3Array, 0, false, bool(or_data[2]))
		_officers.append(off)

func _process(delta: float) -> void:
	_check_timer += delta
	if _check_timer < 0.5 or _player == null:
		return
	_check_timer = 0.0
	var p_pos := _player.global_position
	for u: CharacterBody3D in _units:
		u.set_player_distance(u.global_position.distance_to(p_pos))
	for o: CharacterBody3D in _officers:
		o.set_player_distance(o.global_position.distance_to(p_pos))

	# Prevent duplicate emergency dispatches for the same incident
	if _wanted_mgr:
		var wl: int = _wanted_mgr.wanted_level
		if wl >= 4 and (_last_dispatched_wl < 4 or _last_dispatched_pos.distance_squared_to(_wanted_mgr.last_known_player_pos) > 100.0):
			_last_dispatched_wl = wl
			_last_dispatched_pos = _wanted_mgr.last_known_player_pos
		elif wl < 4:
			_last_dispatched_wl = wl

func find_nearest_interactable_officer(pos: Vector3, max_dist: float = 2.8) -> CharacterBody3D:
	if _wanted_mgr and _wanted_mgr.wanted_level > 0:
		return null
	var best: CharacterBody3D = null
	var best_d := max_dist
	for o: CharacterBody3D in _officers:
		if not o.visible:
			continue
		var d := o.global_position.distance_to(pos)
		if d < best_d:
			best_d = d
			best = o
	return best
