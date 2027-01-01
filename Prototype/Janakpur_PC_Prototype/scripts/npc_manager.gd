extends Node3D
## Upgraded NPC Manager (Phase 14): spawns 10 varied Janakpur pedestrians across
## Janaki Mandir, Vivah Mandap, Janak Chowk, crosswalks, markets, ponds, and residential streets.
## Integrates with DayNightManager and WeatherManager (rain umbrellas) while keeping count capped.

@export var max_active_npcs: int = 12
@export var despawn_distance: float = 220.0
@export var update_interval: float = 0.5

const NPC_SCENE := preload("res://scenes/pedestrian_npc.tscn")
const NPCMeshBuilder := preload("res://scripts/npc_mesh_builder.gd")

var _npcs: Array[CharacterBody3D] = []
var _routes: Array[Dictionary] = []
var _top_mats: Array[StandardMaterial3D] = []
var _bottom_mats: Array[StandardMaterial3D] = []
var _player: Node3D = null
var _dn_mgr: Node3D = null
var _w_mgr: Node3D = null
var _check_timer: float = 0.0

func _ready() -> void:
	_player = get_node_or_null("../Player")
	_dn_mgr = get_node_or_null("../DayNightManager")
	_w_mgr = get_node_or_null("../WeatherManager")
	_init_clothing_materials()
	_init_street_life_routes()
	_spawn_npc_pool()

func _init_clothing_materials() -> void:
	for c: Color in [
		Color(0.92, 0.90, 0.85), # White kurta / shirt
		Color(0.86, 0.48, 0.16), # Saffron / marigold
		Color(0.24, 0.48, 0.72), # Sky / denim blue
		Color(0.68, 0.18, 0.22), # Crimson / maroon saree
		Color(0.28, 0.52, 0.36), # Emerald / olive
		Color(0.82, 0.70, 0.28), # Mustard / festive
		Color(0.42, 0.28, 0.54)  # Plum / violet salwar
	]:
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.85
		_top_mats.append(m)

	for c: Color in [
		Color(0.18, 0.20, 0.24), # Dark trousers
		Color(0.28, 0.24, 0.20), # Brown pants
		Color(0.86, 0.84, 0.78), # White pajama
		Color(0.72, 0.16, 0.20), # Crimson saree skirt
		Color(0.18, 0.44, 0.32)  # Green saree skirt
	]:
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.88
		_bottom_mats.append(m)

func _init_street_life_routes() -> void:
	# 1. Janaki Mandir Plaza Loop
	_routes.append({"pts": PackedVector3Array([
		Vector3(-200, 0.1, -22), Vector3(-150, 0.1, -22),
		Vector3(-150, 0.1, -56), Vector3(-200, 0.1, -56)
	]), "crosswalk": false, "stationary": false})
	# 2. MainAvenue North Sidewalk
	_routes.append({"pts": PackedVector3Array([
		Vector3(-120, 0.15, -9.0), Vector3(-20, 0.15, -9.0),
		Vector3(25, 0.15, -9.0), Vector3(115, 0.15, -9.0)
	]), "crosswalk": false, "stationary": false})
	# 3. MainAvenue South Sidewalk (Market Shops)
	_routes.append({"pts": PackedVector3Array([
		Vector3(-115, 0.15, 9.0), Vector3(-42, 0.15, 9.0),
		Vector3(-20, 0.15, 9.0), Vector3(85, 0.15, 9.0)
	]), "crosswalk": false, "stationary": false})
	# 4. Janak Chowk Zebra Crosswalk (East side x = +18.0)
	_routes.append({"pts": PackedVector3Array([
		Vector3(18.0, 0.15, -9.0), Vector3(18.0, 0.15, 9.0)
	]), "crosswalk": true, "stationary": false})
	# 5. Ram Mandir Perimeter
	_routes.append({"pts": PackedVector3Array([
		Vector3(82, 0.1, 48), Vector3(116, 0.1, 48),
		Vector3(116, 0.1, 84), Vector3(82, 0.1, 84)
	]), "crosswalk": false, "stationary": false})
	# 6. Dhanush Sagar North Ghat
	_routes.append({"pts": PackedVector3Array([
		Vector3(38, 0.75, 122.5), Vector3(122, 0.75, 122.5)
	]), "crosswalk": false, "stationary": false})
	# 7. Ganga Sagar North Ghat
	_routes.append({"pts": PackedVector3Array([
		Vector3(215, 0.75, 94.5), Vector3(320, 0.75, 94.5)
	]), "crosswalk": false, "stationary": false})
	# 8. Residential Street Walk (near House_01..03)
	_routes.append({"pts": PackedVector3Array([
		Vector3(-160, 0.1, 52), Vector3(-95, 0.1, 52)
	]), "crosswalk": false, "stationary": false})
	# 9. Market Stall Shopkeeper / Shopper (near Janak Chowk stall)
	_routes.append({"pts": PackedVector3Array([
		Vector3(-24, 0.1, 12.2)
	]), "crosswalk": false, "stationary": true})
	# 10. Vivah Mandap Visitor
	_routes.append({"pts": PackedVector3Array([
		Vector3(-224, 0.1, -46), Vector3(-196, 0.1, -46)
	]), "crosswalk": false, "stationary": false})
	# 11. Railway Station Platform Commuter
	_routes.append({"pts": PackedVector3Array([
		Vector3(106, 0.65, -240.5), Vector3(134, 0.65, -240.5)
	]), "crosswalk": false, "stationary": false})
	# 12. Market Bazaar Shopper
	_routes.append({"pts": PackedVector3Array([
		Vector3(-36, 0.1, 13.0), Vector3(-96, 0.1, 13.0)
	]), "crosswalk": false, "stationary": false})

func _spawn_npc_pool() -> void:
	var profiles := [
		["Aarav",   NPCMeshBuilder.ClothingStyle.FESTIVE_MITHILA, 0, 0, 0, 2, true,  true],
		["Sita",    NPCMeshBuilder.ClothingStyle.SAREE,           1, 1, 3, 3, false, true],
		["Ramesh",  NPCMeshBuilder.ClothingStyle.CASUAL_SHIRT,    0, 2, 2, 0, false, false],
		["Puja",    NPCMeshBuilder.ClothingStyle.SALWAR_SUIT,     2, 0, 6, 2, false, true],
		["Bibek",   NPCMeshBuilder.ClothingStyle.KURTA_PAJAMA,    0, 1, 1, 2, true,  false],
		["Anjali",  NPCMeshBuilder.ClothingStyle.SAREE,           1, 2, 4, 4, false, true],
		["Santosh", NPCMeshBuilder.ClothingStyle.CASUAL_SHIRT,    3, 0, 0, 1, false, false],
		["Kavita",  NPCMeshBuilder.ClothingStyle.SALWAR_SUIT,     2, 1, 5, 0, false, true],
		["Deepak",  NPCMeshBuilder.ClothingStyle.SHOPKEEPER,      0, 2, 0, 1, false, false],
		["Meena",   NPCMeshBuilder.ClothingStyle.CASUAL_SHIRT,    1, 0, 2, 0, false, true],
		["Bikash",  NPCMeshBuilder.ClothingStyle.KURTA_PAJAMA,    2, 1, 3, 2, false, false],
		["Sunita",  NPCMeshBuilder.ClothingStyle.SAREE,           1, 2, 5, 4, false, true]
	]

	var dialogue_sets := [
		[
			"Namaskar! Janaki Mandir's white palace looks magnificent today.",
			"Vivah Mandap is right on the southwest corner of the temple plaza."
		],
		[
			"Namaste! Head east along Main Avenue if you're looking for Ganga Sagar.",
			"Many families gather on the stone ghats for evening prayers."
		],
		[
			"Welcome to Janak Chowk! Watch for e-rickshaws and motorcycles at the crossing.",
			"If you need tea or sweets, the market shops along South Sidewalk are open."
		],
		[
			"Namaskar! Ram Mandir sits just north of Dhanush Sagar.",
			"Our neighborhood stays peaceful even when the main bazaar gets busy."
		]
	]

	var count := clampi(max_active_npcs, 1, profiles.size())
	for i in count:
		var prof: Array = profiles[i]
		var npc := NPC_SCENE.instantiate() as CharacterBody3D
		npc.name = "NPC_%02d" % (i + 1)
		add_child(npc)

		var d_lines: Array[String] = []
		for l: String in dialogue_sets[i % dialogue_sets.size()]:
			d_lines.append(l)

		var h_scale := 0.94 + float(i % 5) * 0.03
		npc.configure_character(
			npc.name,
			String(prof[0]),
			d_lines,
			h_scale,
			int(prof[1]),
			int(prof[2]),
			int(prof[3]),
			_top_mats[int(prof[4]) % _top_mats.size()],
			_bottom_mats[int(prof[5]) % _bottom_mats.size()],
			bool(prof[6]),
			bool(prof[7])
		)

		var rt: Dictionary = _routes[i % _routes.size()]
		npc.assign_route(rt["pts"] as PackedVector3Array, 0, bool(rt["crosswalk"]), bool(rt["stationary"]))
		_npcs.append(npc)

func _process(delta: float) -> void:
	_check_timer += delta
	if _check_timer < update_interval or _player == null:
		return
	_check_timer = 0.0

	var is_rain: bool = (_w_mgr != null and (_w_mgr.current_weather == _w_mgr.WeatherState.LIGHT_RAIN or _w_mgr.current_weather == _w_mgr.WeatherState.HEAVY_RAIN))
	var is_night: bool = (_dn_mgr != null and _dn_mgr.are_streetlights_on())

	var p_pos := _player.global_position
	for npc: CharacterBody3D in _npcs:
		var d := npc.global_position.distance_to(p_pos)
		npc.set_player_distance(d)
		npc.set_environment_state(is_rain, is_night)
		var keep_mission_npc: bool = (npc.npc_display_name == "Deepak" or npc.npc_display_name == "Kavita")
		if d > despawn_distance and not keep_mission_npc and npc.visible:
			npc.set_active_in_world(false)
		elif (d <= despawn_distance or keep_mission_npc) and not npc.visible:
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
