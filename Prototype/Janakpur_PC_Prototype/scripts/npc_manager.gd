extends Node3D
## Lightweight NPC Manager: defines safe pedestrian routes on Candidate A sidewalks,
## plazas, and pond ghats; pools/spawns 8-12 active NPCs; and deactivates distant NPCs.

@export var max_active_npcs: int = 10
@export var despawn_distance: float = 220.0
@export var update_interval: float = 0.5

const NPC_SCENE := preload("res://scenes/pedestrian_npc.tscn")

var _npcs: Array[CharacterBody3D] = []
var _routes: Array[PackedVector3Array] = []
var _shirt_mats: Array[StandardMaterial3D] = []
var _pants_mats: Array[StandardMaterial3D] = []
var _skin_mat: StandardMaterial3D
var _player: Node3D = null
var _check_timer: float = 0.0

func _ready() -> void:
	_player = get_node_or_null("../Player")
	_init_shared_materials()
	_init_pedestrian_routes()
	_spawn_npc_pool()

func _init_shared_materials() -> void:
	var shirt_colors := [
		Color(0.92, 0.90, 0.86), # White kurta
		Color(0.84, 0.52, 0.22), # Saffron / ochre
		Color(0.28, 0.52, 0.74), # Sky blue
		Color(0.66, 0.24, 0.26), # Maroon
		Color(0.32, 0.54, 0.36), # Olive green
		Color(0.82, 0.72, 0.35)  # Mustard
	]
	for c: Color in shirt_colors:
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.85
		_shirt_mats.append(m)

	var pants_colors := [
		Color(0.20, 0.22, 0.26),
		Color(0.30, 0.26, 0.22),
		Color(0.85, 0.83, 0.78)
	]
	for c: Color in pants_colors:
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.9
		_pants_mats.append(m)

	_skin_mat = StandardMaterial3D.new()
	_skin_mat.albedo_color = Color(0.68, 0.50, 0.38)
	_skin_mat.roughness = 0.75

func _init_pedestrian_routes() -> void:
	# 1. Janaki Mandir Plaza loop (safe on plaza, clear of JanakiMandir & VivahMandap)
	_routes.append(PackedVector3Array([
		Vector3(-200, 0.1, -22), Vector3(-145, 0.1, -22),
		Vector3(-145, 0.1, -58), Vector3(-200, 0.1, -58)
	]))
	# 2. MainAvenue North Sidewalk (z = -9.0)
	_routes.append(PackedVector3Array([
		Vector3(-125, 0.15, -9.0), Vector3(-20, 0.15, -9.0),
		Vector3(25, 0.15, -9.0), Vector3(115, 0.15, -9.0)
	]))
	# 3. MainAvenue South Sidewalk (z = +9.0, along ShopBlocks)
	_routes.append(PackedVector3Array([
		Vector3(-125, 0.15, 9.0), Vector3(-20, 0.15, 9.0),
		Vector3(25, 0.15, 9.0), Vector3(115, 0.15, 9.0)
	]))
	# 4. MainAvenue_NS East Sidewalk (x = +9.0)
	_routes.append(PackedVector3Array([
		Vector3(9.0, 0.15, -75), Vector3(9.0, 0.15, -14),
		Vector3(9.0, 0.15, 14), Vector3(9.0, 0.15, 75)
	]))
	# 5. Ram Mandir Perimeter Walkway
	_routes.append(PackedVector3Array([
		Vector3(82, 0.1, 48), Vector3(116, 0.1, 48),
		Vector3(116, 0.1, 84), Vector3(82, 0.1, 84)
	]))
	# 6. Dhanush Sagar North & West Ghat
	_routes.append(PackedVector3Array([
		Vector3(38, 0.72, 122.5), Vector3(122, 0.72, 122.5),
		Vector3(122, 0.72, 187.5)
	]))
	# 7. Ganga Sagar North Ghat
	_routes.append(PackedVector3Array([
		Vector3(215, 0.72, 94.5), Vector3(320, 0.72, 94.5)
	]))
	# 8. Vivah Mandap Plaza Edge
	_routes.append(PackedVector3Array([
		Vector3(-225, 0.1, -45), Vector3(-195, 0.1, -45),
		Vector3(-195, 0.1, -55)
	]))

func _spawn_npc_pool() -> void:
	var names := [
		"Aarav", "Sita", "Ramesh", "Puja", "Bibek",
		"Anjali", "Santosh", "Kavita", "Deepak", "Meena",
		"Prakash", "Sunita"
	]
	var greetings := [
		"Namaskar! Janaki Mandir is just west along the main avenue.",
		"Good day! Many devotees gather at Ganga Sagar in the evening.",
		"Namaste! The market lanes near Janak Chowk are always lively.",
		"Welcome to Janakpurdham! Ram Mandir sits right beside Dhanush Sagar.",
		"Namaskar! Watch out for vehicles when crossing the main road."
	]

	var count := clampi(max_active_npcs, 1, 20)
	for i in count:
		var npc := NPC_SCENE.instantiate() as CharacterBody3D
		npc.name = "NPC_%02d" % (i + 1)
		add_child(npc)
		var h_scale := 0.93 + float(i % 5) * 0.03
		npc.configure_appearance(
			npc.name,
			names[i % names.size()],
			greetings[i % greetings.size()],
			h_scale,
			_shirt_mats[i % _shirt_mats.size()],
			_pants_mats[i % _pants_mats.size()],
			_skin_mat
		)
		var route_idx := i % _routes.size()
		var start_pt := (i / _routes.size()) % _routes[route_idx].size()
		npc.assign_route(_routes[route_idx], start_pt)
		_npcs.append(npc)

func _process(delta: float) -> void:
	_check_timer += delta
	if _check_timer < update_interval or _player == null:
		return
	_check_timer = 0.0

	var p_pos := _player.global_position
	for npc: CharacterBody3D in _npcs:
		var d := npc.global_position.distance_to(p_pos)
		npc.set_player_distance(d)
		if d > despawn_distance and npc.visible:
			npc.set_active_in_world(false)
		elif d <= despawn_distance and not npc.visible:
			npc.set_active_in_world(true)

func get_active_npc_count() -> int:
	var c := 0
	for npc: CharacterBody3D in _npcs:
		if npc.visible:
			c += 1
	return c

func get_total_npc_count() -> int:
	return _npcs.size()

func find_nearest_interactable_npc(pos: Vector3, max_dist: float = 2.8) -> CharacterBody3D:
	var best: CharacterBody3D = null
	var best_d := max_dist
	for npc: CharacterBody3D in _npcs:
		if not npc.visible:
			continue
		var d := npc.global_position.distance_to(pos)
		if d < best_d:
			best_d = d
			best = npc
	return best
