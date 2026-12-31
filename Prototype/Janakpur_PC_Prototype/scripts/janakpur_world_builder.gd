extends Node3D
## Modular Phase 6 world builder for Candidate A (Central Sacred & Market Core, ~800m x 800m).
## Origin (0, 0, 0) maps approximately to 26.7295 N, 85.9275 E (Janak Chowk prototype center).
## Uses shared materials and primitive geometry for high FPS on integrated Radeon Graphics.

# Shared materials (reused across all nodes to minimize draw calls & RAM)
var _mat_road: StandardMaterial3D
var _mat_narrow_road: StandardMaterial3D
var _mat_sidewalk: StandardMaterial3D
var _mat_plaza: StandardMaterial3D
var _mat_water: StandardMaterial3D
var _mat_ghat: StandardMaterial3D
var _mat_janaki_white: StandardMaterial3D
var _mat_gold_accent: StandardMaterial3D
var _mat_brick_red: StandardMaterial3D
var _mat_pagoda_roof: StandardMaterial3D
var _mat_shop_ochre: StandardMaterial3D
var _mat_shop_blue: StandardMaterial3D
var _mat_shop_cream: StandardMaterial3D
var _mat_shutter: StandardMaterial3D
var _mat_res_wall: StandardMaterial3D
var _mat_tree_trunk: StandardMaterial3D
var _mat_tree_leaf: StandardMaterial3D
var _mat_pole: StandardMaterial3D

func _ready() -> void:
	_init_shared_materials()
	_build_roads_and_sidewalks()
	_build_landmarks()
	_build_market_buildings()
	_build_residential_buildings()
	_build_street_furniture()

func _init_shared_materials() -> void:
	_mat_road = _make_mat(Color(0.19, 0.19, 0.21), 0.9)
	_mat_narrow_road = _make_mat(Color(0.25, 0.24, 0.24), 0.92)
	_mat_sidewalk = _make_mat(Color(0.58, 0.56, 0.52), 0.9)
	_mat_plaza = _make_mat(Color(0.76, 0.72, 0.65), 0.88)
	_mat_water = _make_mat(Color(0.12, 0.42, 0.56), 0.25)
	_mat_ghat = _make_mat(Color(0.64, 0.61, 0.55), 0.88)
	_mat_janaki_white = _make_mat(Color(0.94, 0.92, 0.88), 0.7)
	_mat_gold_accent = _make_mat(Color(0.85, 0.66, 0.22), 0.45)
	_mat_brick_red = _make_mat(Color(0.62, 0.27, 0.21), 0.85)
	_mat_pagoda_roof = _make_mat(Color(0.28, 0.20, 0.14), 0.75)
	_mat_shop_ochre = _make_mat(Color(0.82, 0.69, 0.48), 0.85)
	_mat_shop_blue = _make_mat(Color(0.58, 0.70, 0.78), 0.85)
	_mat_shop_cream = _make_mat(Color(0.84, 0.81, 0.74), 0.85)
	_mat_shutter = _make_mat(Color(0.32, 0.35, 0.38), 0.65)
	_mat_res_wall = _make_mat(Color(0.72, 0.66, 0.60), 0.9)
	_mat_tree_trunk = _make_mat(Color(0.36, 0.25, 0.17), 0.95)
	_mat_tree_leaf = _make_mat(Color(0.20, 0.44, 0.20), 0.9)
	_mat_pole = _make_mat(Color(0.28, 0.30, 0.32), 0.7)

func _make_mat(col: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	return m

func _add_box(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, mat: Material, with_collision: bool = true) -> Node3D:
	var container: Node3D
	if with_collision:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var col := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		col.shape = shape
		body.add_child(col)
		container = body
	else:
		container = Node3D.new()

	container.name = node_name
	container.position = pos
	var mesh_inst := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh_inst.mesh = box
	mesh_inst.material_override = mat
	container.add_child(mesh_inst)
	parent.add_child(container)
	return container

func _add_cylinder(parent: Node3D, node_name: String, pos: Vector3, radius: float, height: float, mat: Material, with_collision: bool = false) -> Node3D:
	var container: Node3D
	if with_collision:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		var col := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = radius
		shape.height = height
		col.shape = shape
		body.add_child(col)
		container = body
	else:
		container = Node3D.new()

	container.name = node_name
	container.position = pos
	var mesh_inst := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = height
	cyl.radial_segments = 12
	mesh_inst.mesh = cyl
	mesh_inst.material_override = mat
	container.add_child(mesh_inst)
	parent.add_child(container)
	return container

func _build_roads_and_sidewalks() -> void:
	var roads := get_node("Roads")
	var sidewalks := get_node("Sidewalks")

	# Main East-West Avenue (Janaki Mandir Plaza <-> Janak Chowk <-> Eastern Ponds)
	_add_box(roads, "MainAvenue_EW", Vector3(40, 0.02, 0), Vector3(680, 0.04, 14), _mat_road, false)
	# Main North-South Avenue (through Janak Chowk)
	_add_box(roads, "MainAvenue_NS", Vector3(0, 0.02, 0), Vector3(14, 0.04, 680), _mat_road, false)

	# Secondary Temple-Pond Ring Road (Ram Mandir / Dhanush Sagar / Ganga Sagar loop)
	_add_box(roads, "PondRoad_North", Vector3(180, 0.02, 40), Vector3(280, 0.04, 10), _mat_road, false)
	_add_box(roads, "PondRoad_South", Vector3(180, 0.02, 220), Vector3(280, 0.04, 10), _mat_road, false)
	_add_box(roads, "PondRoad_West", Vector3(45, 0.02, 130), Vector3(10, 0.04, 190), _mat_road, false)
	_add_box(roads, "PondRoad_East", Vector3(325, 0.02, 130), Vector3(10, 0.04, 190), _mat_road, false)

	# Western Janaki Mandir Approach & Narrow Market Lanes
	_add_box(roads, "JanakiApproach_NS", Vector3(-135, 0.02, -45), Vector3(10, 0.04, 170), _mat_road, false)
	_add_box(roads, "MarketLane_North", Vector3(-70, 0.02, -130), Vector3(140, 0.04, 6), _mat_narrow_road, false)
	_add_box(roads, "MarketLane_South", Vector3(-90, 0.02, 95), Vector3(180, 0.04, 6), _mat_narrow_road, false)
	_add_box(roads, "BazaarAlley_01", Vector3(-75, 0.02, -45), Vector3(6, 0.04, 170), _mat_narrow_road, false)

	# Raised Sidewalks along Main Avenues (visual + light step)
	_add_box(sidewalks, "Sidewalk_EW_North", Vector3(40, 0.06, -9.0), Vector3(680, 0.12, 4.0), _mat_sidewalk, true)
	_add_box(sidewalks, "Sidewalk_EW_South", Vector3(40, 0.06, 9.0), Vector3(680, 0.12, 4.0), _mat_sidewalk, true)
	_add_box(sidewalks, "Sidewalk_NS_West", Vector3(-9.0, 0.06, 0), Vector3(4.0, 0.12, 680), _mat_sidewalk, true)
	_add_box(sidewalks, "Sidewalk_NS_East", Vector3(9.0, 0.06, 0), Vector3(4.0, 0.12, 680), _mat_sidewalk, true)

	# Open Plazas around Janaki Mandir & Janak Chowk
	_add_box(sidewalks, "JanakiMandir_Plaza", Vector3(-179, 0.04, -40), Vector3(95, 0.08, 70), _mat_plaza, true)
	_add_box(sidewalks, "JanakChowk_Plaza", Vector3(0, 0.03, 0), Vector3(32, 0.06, 32), _mat_plaza, false)

func _build_landmarks() -> void:
	var landmarks := get_node("Landmarks")

	# 1. Janaki Mandir (~26.7304 N, 85.9257 E -> (-179, 0, -100))
	var jm := Node3D.new()
	jm.name = "JanakiMandir"
	jm.position = Vector3(-179, 0, -100)
	landmarks.add_child(jm)
	_add_box(jm, "BasePlinth", Vector3(0, 1.0, 0), Vector3(62, 2.0, 50), _mat_janaki_white, true)
	_add_box(jm, "MainPalaceBody", Vector3(0, 7.0, 0), Vector3(54, 10.0, 42), _mat_janaki_white, true)
	_add_box(jm, "UpperGallery", Vector3(0, 14.0, 0), Vector3(36, 4.0, 28), _mat_janaki_white, true)
	_add_cylinder(jm, "CentralDome", Vector3(0, 18.5, 0), 7.5, 5.0, _mat_janaki_white, false)
	_add_cylinder(jm, "CentralSpire", Vector3(0, 22.5, 0), 1.2, 3.5, _mat_gold_accent, false)
	for cx in [-24.0, 24.0]:
		for cz in [-18.0, 18.0]:
			_add_cylinder(jm, "CornerTurret", Vector3(cx, 13.5, cz), 2.8, 7.0, _mat_janaki_white, false)
			_add_cylinder(jm, "TurretCap", Vector3(cx, 17.8, cz), 1.0, 2.0, _mat_gold_accent, false)
	_add_box(jm, "EntranceGate", Vector3(0, 5.0, 23), Vector3(14, 10.0, 5), _mat_janaki_white, true)

	# 2. Vivah Mandap (Southwest corner of Janaki Mandir complex -> (-215, 0, -70))
	var vm := Node3D.new()
	vm.name = "VivahMandap"
	vm.position = Vector3(-215, 0, -70)
	landmarks.add_child(vm)
	_add_box(vm, "MandapPlinth", Vector3(0, 0.75, 0), Vector3(22, 1.5, 22), _mat_plaza, true)
	for px in [-8.0, 8.0]:
		for pz in [-8.0, 8.0]:
			_add_box(vm, "MandapPillar", Vector3(px, 4.5, pz), Vector3(1.6, 6.0, 1.6), _mat_janaki_white, true)
	_add_box(vm, "MandapRoofTier1", Vector3(0, 8.2, 0), Vector3(20, 1.8, 20), _mat_gold_accent, true)
	_add_box(vm, "MandapRoofTier2", Vector3(0, 10.2, 0), Vector3(12, 2.2, 12), _mat_janaki_white, false)
	_add_cylinder(vm, "MandapFinial", Vector3(0, 12.2, 0), 0.9, 2.0, _mat_gold_accent, false)

	# 3. Ram Mandir (~26.7289 N, 85.9285 E -> (99, 0, 66)) - Nepali Pagoda style placeholder
	var rm := Node3D.new()
	rm.name = "RamMandir"
	rm.position = Vector3(99, 0, 66)
	landmarks.add_child(rm)
	_add_box(rm, "PagodaPlinth", Vector3(0, 0.8, 0), Vector3(26, 1.6, 26), _mat_ghat, true)
	_add_box(rm, "SanctumBase", Vector3(0, 4.6, 0), Vector3(16, 6.0, 16), _mat_brick_red, true)
	_add_box(rm, "RoofTier1", Vector3(0, 8.2, 0), Vector3(22, 1.4, 22), _mat_pagoda_roof, true)
	_add_box(rm, "UpperSanctum", Vector3(0, 10.6, 0), Vector3(11, 3.5, 11), _mat_brick_red, true)
	_add_box(rm, "RoofTier2", Vector3(0, 13.0, 0), Vector3(16, 1.3, 16), _mat_pagoda_roof, false)
	_add_box(rm, "RoofTier3", Vector3(0, 15.0, 0), Vector3(10, 1.2, 10), _mat_pagoda_roof, false)
	_add_cylinder(rm, "PagodaGajur", Vector3(0, 16.8, 0), 0.8, 2.5, _mat_gold_accent, false)

	# 4. Dhanush Sagar (~26.7281 N, 85.9283 E -> (80, 0, 155))
	_build_pond(landmarks, "DhanushSagar", Vector3(80, 0, 155), Vector2(85, 60))

	# 5. Ganga Sagar (~26.7283 N, 85.9302 E -> (268, 0, 133))
	_build_pond(landmarks, "GangaSagar", Vector3(268, 0, 133), Vector2(105, 72))

	# 6. Janak Chowk Monument (Approximate prototype center (0, 0, 0))
	var jc := Node3D.new()
	jc.name = "JanakChowk"
	jc.position = Vector3(0, 0, 0)
	landmarks.add_child(jc)
	_add_cylinder(jc, "ChowkBase", Vector3(0, 0.4, 0), 4.5, 0.8, _mat_ghat, true)
	_add_cylinder(jc, "ChowkPillar", Vector3(0, 3.0, 0), 1.4, 4.5, _mat_janaki_white, true)
	_add_cylinder(jc, "ChowkCap", Vector3(0, 5.8, 0), 1.8, 1.0, _mat_gold_accent, false)

func _build_pond(parent: Node3D, pond_name: String, pos: Vector3, dims: Vector2) -> void:
	var pond := Node3D.new()
	pond.name = pond_name
	pond.position = pos
	parent.add_child(pond)

	# Lightweight water surface (no expensive real-time reflections)
	_add_box(pond, "WaterSurface", Vector3(0, 0.04, 0), Vector3(dims.x, 0.08, dims.y), _mat_water, true)

	# Stepped stone ghat walls on all 4 sides
	var w := dims.x
	var d := dims.y
	var ghat_t := 5.0
	_add_box(pond, "Ghat_North", Vector3(0, 0.35, -d * 0.5 - ghat_t * 0.5), Vector3(w + ghat_t * 2.0, 0.7, ghat_t), _mat_ghat, true)
	_add_box(pond, "Ghat_South", Vector3(0, 0.35, d * 0.5 + ghat_t * 0.5), Vector3(w + ghat_t * 2.0, 0.7, ghat_t), _mat_ghat, true)
	_add_box(pond, "Ghat_West", Vector3(-w * 0.5 - ghat_t * 0.5, 0.35, 0), Vector3(ghat_t, 0.7, d), _mat_ghat, true)
	_add_box(pond, "Ghat_East", Vector3(w * 0.5 + ghat_t * 0.5, 0.35, 0), Vector3(ghat_t, 0.7, d), _mat_ghat, true)

func _build_market_buildings() -> void:
	var market := get_node("MarketBuildings")
	var shop_mats := [_mat_shop_ochre, _mat_shop_blue, _mat_shop_cream]

	# Commercial shop rows along MainAvenue_EW and BazaarAlley
	var shop_positions := [
		Vector3(-42, 0, 22), Vector3(-72, 0, 22), Vector3(-102, 0, 22),
		Vector3(36, 0, -22), Vector3(66, 0, -22), Vector3(96, 0, -22),
		Vector3(-42, 0, -22), Vector3(-72, 0, -22),
		Vector3(-102, 0, -75), Vector3(-102, 0, -105),
		Vector3(24, 0, 42), Vector3(24, 0, 72)
	]

	for i in shop_positions.size():
		var p: Vector3 = shop_positions[i]
		var mat: Material = shop_mats[i % shop_mats.size()]
		var b_name := "ShopBlock_%02d" % (i + 1)
		var shop := Node3D.new()
		shop.name = b_name
		shop.position = p
		market.add_child(shop)
		# Ground floor shutter band + upper painted facade
		_add_box(shop, "GroundShops", Vector3(0, 1.8, 0), Vector3(20, 3.6, 14), _mat_shutter, true)
		_add_box(shop, "UpperFloor", Vector3(0, 5.6, 0), Vector3(20, 4.0, 14), mat, true)

func _build_residential_buildings() -> void:
	var res := get_node("ResidentialBuildings")
	var res_positions := [
		Vector3(-155, 0, 65), Vector3(-125, 0, 65), Vector3(-95, 0, 65),
		Vector3(-155, 0, 125), Vector3(-125, 0, 125),
		Vector3(-45, 0, -155), Vector3(-75, 0, -155),
		Vector3(165, 0, -45), Vector3(195, 0, -45), Vector3(225, 0, -45)
	]

	for i in res_positions.size():
		var p: Vector3 = res_positions[i]
		var h := 6.0 if (i % 2 == 0) else 8.5
		_add_box(res, "House_%02d" % (i + 1), Vector3(p.x, h * 0.5, p.z), Vector3(16, h, 13), _mat_res_wall, true)

	# Simple boundary walls along temple/residential edges
	_add_box(res, "BoundaryWall_West", Vector3(-240, 1.2, 0), Vector3(1.0, 2.4, 220), _mat_res_wall, true)
	_add_box(res, "BoundaryWall_South", Vector3(-110, 1.2, 155), Vector3(160, 2.4, 1.0), _mat_res_wall, true)

func _build_street_furniture() -> void:
	var furn := get_node("StreetFurniture")

	# Lightweight streetlamps (geometry only, no extra GPU point lights)
	for x in [-160, -100, -40, 40, 100, 160, 240]:
		_add_cylinder(furn, "LampPost_%d" % x, Vector3(x, 3.0, -10.5), 0.14, 6.0, _mat_pole, false)
		_add_box(furn, "LampHead_%d" % x, Vector3(x, 6.1, -9.8), Vector3(0.6, 0.25, 1.4), _mat_gold_accent, false)

	# Simple Terai trees around plazas & pond ghats
	var tree_spots := [
		Vector3(-130, 0, -12), Vector3(-130, 0, 12),
		Vector3(35, 0, 65), Vector3(145, 0, 120),
		Vector3(210, 0, 120), Vector3(268, 0, 82),
		Vector3(80, 0, 112), Vector3(-25, 0, -45)
	]
	for i in tree_spots.size():
		var t_pos: Vector3 = tree_spots[i]
		var tree := Node3D.new()
		tree.name = "Tree_%02d" % (i + 1)
		tree.position = t_pos
		furn.add_child(tree)
		_add_cylinder(tree, "Trunk", Vector3(0, 2.0, 0), 0.35, 4.0, _mat_tree_trunk, true)
		_add_box(tree, "Canopy", Vector3(0, 5.2, 0), Vector3(4.2, 3.4, 4.2), _mat_tree_leaf, false)
