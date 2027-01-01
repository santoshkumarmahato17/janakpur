extends Node3D
## Lazy-loads 1 active building interior at a time at INTERIOR_ORIGIN (Phase 25).

signal interior_entered(building_id: String, building_name: String)
signal interior_exited(building_id: String)
signal interaction_feedback(message: String)

const DoorScript := preload("res://scripts/interiors/interior_door.gd")
const BuildingScript := preload("res://scripts/interiors/interior_building.gd")

const INTERIOR_ORIGIN := Vector3(0.0, -80.0, 0.0)
const DOOR_INTERACT_RADIUS := 3.2
const FURNITURE_INTERACT_RADIUS := 2.8

const BUILDING_DEFS := [
	{"id": "grocery_01", "name": "Mithila General Grocery", "type": "SHOP", "shop_id": "grocery_01", "door_pos": Vector3(-42.0, 0.0, 14.8), "door_yaw": 0.0, "exit_pos": Vector3(-42.0, 1.0, 13.0)},
	{"id": "food_01", "name": "Janakpur Chaat & Snacks", "type": "SHOP", "shop_id": "food_01", "door_pos": Vector3(36.0, 0.0, -14.8), "door_yaw": PI, "exit_pos": Vector3(36.0, 1.0, -13.0)},
	{"id": "drinks_01", "name": "Maithili Tea & Lassi Corner", "type": "SHOP", "shop_id": "drinks_01", "door_pos": Vector3(-102.0, 0.0, 14.8), "door_yaw": 0.0, "exit_pos": Vector3(-102.0, 1.0, 13.0)},
	{"id": "utility_01", "name": "Bazaar Utility & Hardware", "type": "SHOP", "shop_id": "utility_01", "door_pos": Vector3(96.0, 0.0, -14.8), "door_yaw": PI, "exit_pos": Vector3(96.0, 1.0, -13.0)},
	{"id": "house_01", "name": "Residential House 1", "type": "HOUSE_A", "shop_id": "", "door_pos": Vector3(-155.0, 0.0, 58.8), "door_yaw": 0.0, "exit_pos": Vector3(-155.0, 1.0, 56.5)},
	{"id": "house_02", "name": "Residential House 2", "type": "HOUSE_B", "shop_id": "", "door_pos": Vector3(-125.0, 0.0, 58.3), "door_yaw": 0.0, "exit_pos": Vector3(-125.0, 1.0, 56.0)},
	{"id": "janaki_mandir_hall", "name": "Janaki Mandir Inner Hall", "type": "LANDMARK", "shop_id": "", "door_pos": Vector3(-179.0, 0.5, -73.8), "door_yaw": PI, "exit_pos": Vector3(-179.0, 1.5, -71.2)},
]

var exterior_doors: Array[Node3D] = []
var active_building: Node3D = null
var current_building_id: String = ""
var current_building_name: String = ""
var exterior_exit_pos: Vector3 = Vector3.ZERO
var _defs_by_id: Dictionary = {}

func _ready() -> void:
	for d: Dictionary in BUILDING_DEFS:
		var b_id: String = str(d["id"])
		_defs_by_id[b_id] = d
		var door: Node3D = DoorScript.new()
		door.name = "Door_%s" % b_id
		door.position = d["door_pos"]
		door.rotation.y = float(d["door_yaw"])
		add_child(door)
		door.setup(b_id, str(d["name"]), false)
		exterior_doors.append(door)

func is_inside_interior() -> bool:
	return current_building_id != "" and active_building != null

func get_building_def(b_id: String) -> Dictionary:
	if _defs_by_id.has(b_id):
		return _defs_by_id[b_id]
	return {}

func find_nearest_door(player_pos: Vector3) -> Node3D:
	var best: Node3D = null
	var best_dist: float = DOOR_INTERACT_RADIUS
	if is_inside_interior() and active_building and active_building.exit_door:
		var d: float = player_pos.distance_to(active_building.exit_door.global_position)
		if d <= DOOR_INTERACT_RADIUS:
			return active_building.exit_door
	else:
		for door: Node3D in exterior_doors:
			var d: float = player_pos.distance_to(door.global_position)
			if d < best_dist:
				best_dist = d
				best = door
	return best

func find_nearest_furniture(player_pos: Vector3) -> Node3D:
	if not is_inside_interior() or active_building == null:
		return null
	var best: Node3D = null
	var best_dist: float = FURNITURE_INTERACT_RADIUS
	for f: Node3D in active_building.interactables:
		var d: float = player_pos.distance_to(f.global_position)
		if d < best_dist:
			best_dist = d
			best = f
	return best

func enter_building(b_id: String, player: Node3D) -> bool:
	if player == null or player.get("in_vehicle"):
		return false
	if not _defs_by_id.has(b_id):
		return false
	var def: Dictionary = _defs_by_id[b_id]
	if active_building:
		remove_child(active_building)
		active_building.queue_free()
		active_building = null

	for door: Node3D in exterior_doors:
		door.set_open(door.building_id == b_id)

	var b: Node3D = BuildingScript.new()
	b.name = "ActiveInterior_%s" % b_id
	b.position = INTERIOR_ORIGIN
	add_child(b)
	b.build_interior(b_id, str(def["name"]), str(def["type"]), str(def["shop_id"]))

	active_building = b
	current_building_id = b_id
	current_building_name = str(def["name"])
	exterior_exit_pos = def["exit_pos"]

	player.global_position = INTERIOR_ORIGIN + b.spawn_local_pos
	player.velocity = Vector3.ZERO
	if player.get("camera_rig") and player.camera_rig.has_method("set_indoor_mode"):
		player.camera_rig.set_indoor_mode(true, 2.2, 0.0)
	interior_entered.emit(current_building_id, current_building_name)
	interaction_feedback.emit("Entered %s" % current_building_name)
	return true

func exit_building(player: Node3D) -> bool:
	if not is_inside_interior():
		return false
	var old_id: String = current_building_id
	var exit_pos: Vector3 = exterior_exit_pos
	if active_building:
		remove_child(active_building)
		active_building.queue_free()
		active_building = null
	current_building_id = ""
	current_building_name = ""
	for door: Node3D in exterior_doors:
		door.set_open(false)
	if player:
		player.global_position = exit_pos
		player.velocity = Vector3.ZERO
		if player.get("camera_rig") and player.camera_rig.has_method("set_indoor_mode"):
			player.camera_rig.set_indoor_mode(false)
	interior_exited.emit(old_id)
	interaction_feedback.emit("Exited to Janakpur")
	return true

func handle_door_interaction(door: Node3D, player: Node3D) -> bool:
	if door == null or player == null or player.get("in_vehicle"):
		return false
	door.trigger()
	if door.is_exit_door:
		return exit_building(player)
	return enter_building(door.building_id, player)
