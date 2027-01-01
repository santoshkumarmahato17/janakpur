extends Node3D
## Phase 10 Upgraded World Builder for Candidate A (Central Sacred & Market Core, ~800m x 800m).
## Preserves all Phase 6-9 coordinates, collision layers, NPC routes, and Traffic routes while
## upgrading landmarks, markets, residential buildings, roads, ponds, and Janakpur cultural details.

const JMats := preload("res://scripts/janakpur_materials.gd")
const JLandmarks := preload("res://scripts/janakpur_landmark_builder.gd")

func _ready() -> void:
	JMats.ensure_initialized()
	var ground_mesh := get_node_or_null("Terrain/Ground800m/MeshInstance3D") as MeshInstance3D
	if ground_mesh:
		ground_mesh.material_override = JMats.mat_terrain
	_build_roads_and_sidewalks()
	JLandmarks.build_all_landmarks(get_node("Landmarks"))
	_build_market_buildings()
	_build_residential_buildings()
	_build_street_furniture()
	_build_landmark_surroundings()
	_build_airport()

func _add_box(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, mat: Material, with_collision: bool = true, vis_end: float = 0.0) -> Node3D:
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
	if vis_end > 0.0:
		mesh_inst.visibility_range_end = vis_end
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

func _add_multimesh_box(parent: Node3D, node_name: String, size: Vector3, mat: Material, xforms: Array[Transform3D]) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = xforms.size()
	var box := BoxMesh.new()
	box.size = size
	mm.mesh = box
	for i in range(xforms.size()):
		mm.set_instance_transform(i, xforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	parent.add_child(mmi)

func _build_roads_and_sidewalks() -> void:
	var roads := get_node("Roads")
	var sidewalks := get_node("Sidewalks")

	# Main Avenues & Pond Ring Road (exact Phase 6-9 coordinates preserved)
	_add_box(roads, "MainAvenue_EW", Vector3(40, 0.02, 0), Vector3(680, 0.04, 14), JMats.mat_asphalt, false)
	_add_box(roads, "MainAvenue_NS", Vector3(0, 0.02, 0), Vector3(14, 0.04, 680), JMats.mat_asphalt, false)

	_add_box(roads, "PondRoad_North", Vector3(180, 0.02, 40), Vector3(280, 0.04, 10), JMats.mat_asphalt, false)
	_add_box(roads, "PondRoad_South", Vector3(180, 0.02, 220), Vector3(280, 0.04, 10), JMats.mat_asphalt, false)
	_add_box(roads, "PondRoad_West", Vector3(45, 0.02, 130), Vector3(10, 0.04, 190), JMats.mat_asphalt, false)
	_add_box(roads, "PondRoad_East", Vector3(325, 0.02, 130), Vector3(10, 0.04, 190), JMats.mat_asphalt, false)

	_add_box(roads, "JanakiApproach_NS", Vector3(-135, 0.02, -45), Vector3(10, 0.04, 170), JMats.mat_asphalt, false)
	_add_box(roads, "MarketLane_North", Vector3(-70, 0.02, -130), Vector3(140, 0.04, 6), JMats.mat_narrow_road, false)
	_add_box(roads, "MarketLane_South", Vector3(-90, 0.02, 95), Vector3(180, 0.04, 6), JMats.mat_narrow_road, false)
	_add_box(roads, "BazaarAlley_01", Vector3(-75, 0.02, -45), Vector3(6, 0.04, 170), JMats.mat_narrow_road, false)

	# Dashed White Center Lane Markings (MultiMeshInstance3D!)
	var dash_xf: Array[Transform3D] = []
	for x in range(-260, 340, 12):
		if absi(x) < 20 or absi(x - 45) < 10 or absi(x + 135) < 10:
			continue
		dash_xf.append(Transform3D(Basis.IDENTITY, Vector3(float(x), 0.045, 0.0)))
	_add_multimesh_box(roads, "LaneDashes_EW", Vector3(4.5, 0.01, 0.22), JMats.mat_lane_white, dash_xf)

	var dash_ns_xf: Array[Transform3D] = []
	for z in range(-260, 260, 12):
		if absi(z) < 20:
			continue
		dash_ns_xf.append(Transform3D(Basis.IDENTITY, Vector3(0.0, 0.045, float(z))))
	_add_multimesh_box(roads, "LaneDashes_NS", Vector3(0.22, 0.01, 4.5), JMats.mat_lane_white, dash_ns_xf)

	# Pedestrian Crosswalk Stripes near Janak Chowk & Signal Intersections (MultiMeshInstance3D!)
	var zebra_xf: Array[Transform3D] = []
	for z_off in [-4.5, -2.7, -0.9, 0.9, 2.7, 4.5]:
		zebra_xf.append(Transform3D(Basis.IDENTITY, Vector3(-18.0, 0.046, z_off)))
		zebra_xf.append(Transform3D(Basis.IDENTITY, Vector3(18.0, 0.046, z_off)))
		zebra_xf.append(Transform3D(Basis.IDENTITY, Vector3(36.0, 0.046, z_off)))
		zebra_xf.append(Transform3D(Basis.IDENTITY, Vector3(-126.0, 0.046, z_off)))
	_add_multimesh_box(roads, "CrosswalkStripes", Vector3(2.8, 0.01, 0.7), JMats.mat_lane_white, zebra_xf)

	# Drainage Grate Covers along road edges (MultiMeshInstance3D!)
	var drain_xf: Array[Transform3D] = []
	for x in range(-200, 280, 35):
		if absi(x) < 20:
			continue
		drain_xf.append(Transform3D(Basis.IDENTITY, Vector3(float(x), 0.045, -6.5)))
		drain_xf.append(Transform3D(Basis.IDENTITY, Vector3(float(x), 0.045, 6.5)))
	_add_multimesh_box(roads, "DrainageCovers", Vector3(1.1, 0.015, 0.65), JMats.mat_drain, drain_xf)

	# Raised Sidewalks + Curbs along Main Avenues
	_add_box(sidewalks, "Sidewalk_EW_North", Vector3(40, 0.06, -9.0), Vector3(680, 0.12, 4.0), JMats.mat_sidewalk, true)
	_add_box(sidewalks, "Sidewalk_EW_South", Vector3(40, 0.06, 9.0), Vector3(680, 0.12, 4.0), JMats.mat_sidewalk, true)
	_add_box(sidewalks, "Sidewalk_NS_West", Vector3(-9.0, 0.06, 0), Vector3(4.0, 0.12, 680), JMats.mat_sidewalk, true)
	_add_box(sidewalks, "Sidewalk_NS_East", Vector3(9.0, 0.06, 0), Vector3(4.0, 0.12, 680), JMats.mat_sidewalk, true)

	_add_box(sidewalks, "Curb_EW_N", Vector3(40, 0.07, -7.1), Vector3(680, 0.14, 0.25), JMats.mat_curb, false, 200.0)
	_add_box(sidewalks, "Curb_EW_S", Vector3(40, 0.07, 7.1), Vector3(680, 0.14, 0.25), JMats.mat_curb, false, 200.0)
	_add_box(sidewalks, "Curb_NS_W", Vector3(-7.1, 0.07, 0), Vector3(0.25, 0.14, 680), JMats.mat_curb, false, 200.0)
	_add_box(sidewalks, "Curb_NS_E", Vector3(7.1, 0.07, 0), Vector3(0.25, 0.14, 680), JMats.mat_curb, false, 200.0)

	# Intersection Stop Lines & Subtle Road Surface Variations (MultiMeshInstance3D)
	var stop_xf: Array[Transform3D] = [
		Transform3D(Basis.IDENTITY, Vector3(-19.5, 0.045, 3.5)),
		Transform3D(Basis.IDENTITY, Vector3(19.5, 0.045, -3.5)),
		Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-3.5, 0.045, -19.5)),
		Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(3.5, 0.045, 19.5)),
		Transform3D(Basis.IDENTITY, Vector3(-129.0, 0.045, 3.5)),
		Transform3D(Basis.IDENTITY, Vector3(51.0, 0.045, -3.5))
	]
	_add_multimesh_box(roads, "StopLines", Vector3(0.45, 0.012, 5.4), JMats.mat_lane_white, stop_xf)

	var patch_xf: Array[Transform3D] = []
	for px: float in [-180.0, -90.0, -32.0, 28.0, 82.0, 150.0, 220.0]:
		patch_xf.append(Transform3D(Basis.IDENTITY, Vector3(px, 0.043, 2.2 if int(px) % 20 == 0 else -2.4)))
	for pz: float in [-160.0, -85.0, 55.0, 140.0]:
		patch_xf.append(Transform3D(Basis.IDENTITY, Vector3(-2.1 if int(pz) % 20 == 0 else 2.1, 0.043, pz)))
	_add_multimesh_box(roads, "AsphaltPatches", Vector3(5.5, 0.008, 2.8), JMats.mat_narrow_road, patch_xf)

	# Open Plazas around Janaki Mandir & Janak Chowk
	_add_box(sidewalks, "JanakiMandir_Plaza", Vector3(-179, 0.04, -40), Vector3(95, 0.08, 70), JMats.mat_plaza, true)
	_add_box(sidewalks, "JanakChowk_Plaza", Vector3(0, 0.03, 0), Vector3(32, 0.06, 32), JMats.mat_plaza, false)

func _build_market_buildings() -> void:
	var market := get_node("MarketBuildings")

	# 12 commercial blocks across 6 distinct shop categories:
	# 0=Grocery, 1=Clothing, 2=Tea Shop, 3=Restaurant, 4=Electronics, 5=General Store
	var shop_specs := [
		[Vector3(-42, 0, 22), 0.0, 0, 20.0, 2],
		[Vector3(-72, 0, 22), 0.0, 1, 22.0, 3],
		[Vector3(-102, 0, 22), 0.0, 2, 18.0, 2],
		[Vector3(36, 0, -22), PI, 3, 21.0, 3],
		[Vector3(66, 0, -22), PI, 4, 20.0, 2],
		[Vector3(96, 0, -22), PI, 5, 22.0, 2],
		[Vector3(-42, 0, -22), PI, 1, 20.0, 3],
		[Vector3(-72, 0, -22), PI, 3, 19.0, 2],
		[Vector3(-102, 0, -75), PI * 0.5, 0, 18.0, 2],
		[Vector3(-102, 0, -105), PI * 0.5, 2, 20.0, 2],
		[Vector3(24, 0, 42), -PI * 0.5, 4, 20.0, 3],
		[Vector3(24, 0, 72), -PI * 0.5, 5, 19.0, 2]
	]

	for i in shop_specs.size():
		var spec: Array = shop_specs[i]
		var pos: Vector3 = spec[0]
		var yaw: float = spec[1]
		var cat: int = spec[2]
		var w: float = spec[3]
		var stories: int = spec[4]

		var shop := Node3D.new()
		shop.name = "ShopBlock_%02d" % (i + 1)
		shop.position = pos
		shop.rotation.y = yaw
		market.add_child(shop)

		var depth := 14.0
		var wall_mat := JMats.shop_wall_mats[cat]
		var awn_mat := JMats.shop_awning_mats[cat]
		var sign_mat := JMats.shop_sign_mats[cat]

		# Ground floor shop + shutter / glass storefront (front faces -Z local)
		_add_box(shop, "GroundBody", Vector3(0, 1.8, 0), Vector3(w, 3.6, depth), wall_mat, true)
		_add_box(shop, "ShutterLeft", Vector3(-w * 0.25, 1.5, -depth * 0.5 - 0.05), Vector3(w * 0.36, 2.8, 0.12), JMats.mat_shutter, false, 165.0)
		_add_box(shop, "StoreGlassRight", Vector3(w * 0.22, 1.55, -depth * 0.5 - 0.05), Vector3(w * 0.38, 2.5, 0.12), JMats.mat_glass, false, 165.0)
		_add_box(shop, "ShopAwning", Vector3(0, 3.2, -depth * 0.5 - 0.8), Vector3(w * 0.92, 0.22, 1.6), awn_mat, false, 240.0)
		_add_box(shop, "Signboard", Vector3(0, 3.9, -depth * 0.5 - 0.15), Vector3(w * 0.72, 0.85, 0.18), sign_mat, false, 220.0)

		# Upper residential stories + windows + balconies + parapet
		var upper_h := 3.4 * float(stories - 1)
		_add_box(shop, "UpperBody", Vector3(0, 3.6 + upper_h * 0.5, 0), Vector3(w, upper_h, depth), wall_mat, true)
		for st_idx in range(1, stories):
			var fy := 3.6 + float(st_idx - 1) * 3.4 + 1.6
			_add_box(shop, "Balcony_%d" % st_idx, Vector3(0, fy - 1.1, -depth * 0.5 - 0.55), Vector3(w * 0.75, 0.22, 1.1), JMats.mat_roof_concrete, false, 170.0)
			_add_box(shop, "BalconyRail_%d" % st_idx, Vector3(0, fy - 0.55, -depth * 0.5 - 1.05), Vector3(w * 0.75, 0.85, 0.10), JMats.mat_railing, false, 150.0)
			for wx in [-w * 0.28, 0.0, w * 0.28]:
				_add_box(shop, "Win_%d_%d" % [st_idx, int(wx)], Vector3(wx, fy, -depth * 0.5 - 0.05), Vector3(1.8, 1.4, 0.10), JMats.mat_glass, false, 150.0)

		var roof_y := 3.6 + upper_h
		_add_box(shop, "RoofParapet", Vector3(0, roof_y + 0.35, 0), Vector3(w + 0.2, 0.7, depth + 0.2), JMats.mat_roof_concrete, false, 240.0)

		# Phase 28: Mithila facade frieze band + varied rooftop details (AC / tank / solar)
		if i % 2 == 0:
			_add_box(shop, "MithilaFrieze", Vector3(0, 3.55, -depth * 0.5 - 0.08), Vector3(w * 0.88, 0.26, 0.08), JMats.mat_mithila_band, false, 160.0)
		if i % 3 == 0:
			_add_box(shop, "RoofTank", Vector3(w * 0.28, roof_y + 0.85, 2.5), Vector3(1.1, 1.3, 1.1), JMats.mat_tank_blue, false, 160.0)
		elif i % 3 == 1:
			_add_box(shop, "RoofAC", Vector3(-w * 0.25, roof_y + 0.45, 2.0), Vector3(1.4, 0.7, 0.9), JMats.mat_railing, false, 160.0)
		else:
			_add_box(shop, "RoofSolar", Vector3(0.0, roof_y + 0.38, 1.5), Vector3(2.8, 0.14, 1.6), JMats.mat_glass, false, 160.0)

		# Exterior staircase on alternating shops
		if i % 2 == 0:
			_add_box(shop, "ExtStair", Vector3(w * 0.5 + 0.7, 2.2, 1.0), Vector3(1.2, 4.4, 4.2), JMats.mat_roof_concrete, true)

func _build_residential_buildings() -> void:
	var res := get_node("ResidentialBuildings")
	var res_specs := [
		[Vector3(-155, 0, 65), 1, 16.0, 12.0, 0],
		[Vector3(-125, 0, 65), 2, 15.0, 13.0, 1],
		[Vector3(-95, 0, 65),  3, 17.0, 12.0, 2],
		[Vector3(-155, 0, 125), 2, 16.0, 14.0, 3],
		[Vector3(-125, 0, 125), 1, 14.0, 12.0, 0],
		[Vector3(-45, 0, -155), 2, 16.0, 13.0, 1],
		[Vector3(-75, 0, -155), 3, 15.0, 12.0, 2],
		[Vector3(165, 0, -45), 2, 16.0, 13.0, 3],
		[Vector3(195, 0, -45), 1, 15.0, 12.0, 0],
		[Vector3(225, 0, -45), 2, 17.0, 13.0, 1]
	]

	for i in res_specs.size():
		var sp: Array = res_specs[i]
		var pos: Vector3 = sp[0]
		var stories: int = sp[1]
		var w: float = sp[2]
		var d: float = sp[3]
		var pal_idx: int = sp[4]

		var house := Node3D.new()
		house.name = "House_%02d" % (i + 1)
		house.position = pos
		res.add_child(house)

		var h := 3.3 * float(stories)
		var wall_mat := JMats.res_wall_mats[pal_idx]
		_add_box(house, "Body", Vector3(0, h * 0.5, 0), Vector3(w, h, d), wall_mat, true)
		_add_box(house, "FrontDoor", Vector3(0, 1.15, -d * 0.5 - 0.05), Vector3(1.4, 2.3, 0.12), JMats.mat_wood, false, 150.0)

		for st_idx in range(stories):
			var fy := float(st_idx) * 3.3 + 1.7
			for wx in [-w * 0.28, w * 0.28]:
				_add_box(house, "Win_%d_%d" % [st_idx, int(wx)], Vector3(wx, fy, -d * 0.5 - 0.05), Vector3(1.6, 1.3, 0.10), JMats.mat_glass, false, 150.0)
			if st_idx >= 1:
				_add_box(house, "Balcony_%d" % st_idx, Vector3(0, fy - 1.15, -d * 0.5 - 0.5), Vector3(w * 0.55, 0.2, 1.0), JMats.mat_roof_concrete, false, 165.0)

		# Flat rooftop parapet + rooftop water tank (authentic Janakpur/Nepal detail!)
		_add_box(house, "Parapet", Vector3(0, h + 0.35, 0), Vector3(w + 0.2, 0.7, d + 0.2), JMats.mat_roof_concrete, false, 240.0)
		var tank_mat := JMats.mat_tank_black if (i % 2 == 0) else JMats.mat_tank_blue
		var tank := _add_cylinder(house, "WaterTank", Vector3(w * 0.25, h + 0.9, d * 0.2), 0.75, 1.3, tank_mat, false)
		(tank.get_child(0) as MeshInstance3D).visibility_range_end = 180.0

		# Small walled courtyard on select houses
		if i % 3 == 0:
			_add_box(house, "CourtyardWall_L", Vector3(-w * 0.5, 1.0, -d * 0.5 - 3.0), Vector3(0.4, 2.0, 6.0), wall_mat, true)
			_add_box(house, "CourtyardWall_R", Vector3(w * 0.5, 1.0, -d * 0.5 - 3.0), Vector3(0.4, 2.0, 6.0), wall_mat, true)

	# Boundary walls
	_add_box(res, "BoundaryWall_West", Vector3(-240, 1.2, 0), Vector3(1.0, 2.4, 220), JMats.res_wall_mats[0], true)
	_add_box(res, "BoundaryWall_South", Vector3(-110, 1.2, 155), Vector3(160, 2.4, 1.0), JMats.res_wall_mats[2], true)

	# Phase 15: Janakpur Police Chowki / Station Exterior at (-155, 0, 32)
	var ps := Node3D.new()
	ps.name = "PoliceStation"
	ps.position = Vector3(-155, 0, 32)
	res.add_child(ps)
	_add_box(ps, "ParkingLot", Vector3(0, 0.03, -12), Vector3(28, 0.06, 14), JMats.mat_asphalt, false)
	_add_box(ps, "StationBody", Vector3(0, 3.4, 2), Vector3(22, 6.8, 12), JMats.mat_janaki_cream, true)
	_add_box(ps, "NavyBand", Vector3(0, 3.6, -4.05), Vector3(22.2, 0.8, 0.14), JMats.shop_sign_mats[4], false, 220.0)
	_add_box(ps, "Signboard", Vector3(0, 5.2, -4.12), Vector3(9.0, 1.1, 0.18), JMats.shop_sign_mats[4], false, 240.0)
	_add_box(ps, "EntranceSteps", Vector3(0, 0.3, -4.8), Vector3(6.0, 0.6, 1.6), JMats.mat_plaza, true)
	_add_box(ps, "EntranceDoor", Vector3(0, 1.8, -4.05), Vector3(3.0, 2.8, 0.14), JMats.mat_glass, false, 180.0)
	_add_box(ps, "RoofParapet", Vector3(0, 7.1, 2), Vector3(22.2, 0.6, 12.2), JMats.mat_roof_concrete, false, 240.0)

func _build_street_furniture() -> void:
	var furn := get_node("StreetFurniture")

	# Streetlights & utility poles batched via MultiMeshInstance3D!
	var pole_x := [-200, -160, -100, -40, 40, 100, 160, 240]
	var post_xf: Array[Transform3D] = []
	var arm_xf: Array[Transform3D] = []
	var head_xf: Array[Transform3D] = []
	for idx in pole_x.size():
		var x: float = float(pole_x[idx])
		post_xf.append(Transform3D(Basis.IDENTITY, Vector3(x, 3.2, -10.5)))
		arm_xf.append(Transform3D(Basis.IDENTITY, Vector3(x, 6.3, -9.5)))
		head_xf.append(Transform3D(Basis.IDENTITY, Vector3(x, 6.18, -8.7)))
		if idx < pole_x.size() - 1:
			var next_x: float = float(pole_x[idx + 1])
			var span := next_x - x
			_add_box(furn, "OverheadWire_%d" % idx, Vector3((x + next_x) * 0.5, 6.0, -10.5), Vector3(span, 0.04, 0.04), JMats.mat_wire, false, 140.0)

	_add_multimesh_cyl(furn, "LampPosts", 0.13, 6.4, JMats.mat_pole, post_xf, 240.0)
	_add_multimesh_box(furn, "LampArms", Vector3(0.22, 0.18, 2.0), JMats.mat_pole, arm_xf)
	_add_multimesh_box(furn, "LampHeads", Vector3(0.55, 0.14, 0.8), JMats.mat_lamp_bulb, head_xf)

	# Small Cultural Market / Flower Stalls (clear of sidewalks & roads!)
	var stall_spots := [
		[Vector3(-152, 0, -16), 0], # Flower stall near Janaki Mandir plaza
		[Vector3(-142, 0, -16), 2], # Tea stall
		[Vector3(-24, 0, 14), 1],   # Market stall near Janak Chowk
		[Vector3(24, 0, 14), 3]     # Snack stall
	]
	for i in stall_spots.size():
		var st_pos: Vector3 = stall_spots[i][0]
		var cat: int = stall_spots[i][1]
		var stall := Node3D.new()
		stall.name = "StreetStall_%02d" % (i + 1)
		stall.position = st_pos
		furn.add_child(stall)
		_add_box(stall, "Counter", Vector3(0, 0.55, 0), Vector3(2.8, 1.1, 1.4), JMats.mat_wood, true)
		_add_box(stall, "Canopy", Vector3(0, 2.2, 0), Vector3(3.1, 0.18, 1.8), JMats.shop_awning_mats[cat], false, 180.0)
		_add_box(stall, "MithilaTrim", Vector3(0, 2.05, 0.92), Vector3(3.0, 0.22, 0.06), JMats.mat_mithila_band, false, 150.0)

	# Terai Peepal / Banyan Trees batched via MultiMeshInstance3D (colliders kept per trunk)
	var tree_spots := [
		Vector3(-130, 0, -14), Vector3(-130, 0, 14),
		Vector3(35, 0, 65), Vector3(145, 0, 120),
		Vector3(210, 0, 120), Vector3(268, 0, 82),
		Vector3(80, 0, 112), Vector3(-25, 0, -45),
		Vector3(268, 0, 185), Vector3(80, 0, 198),
		Vector3(-12, 0, -175), Vector3(12, 0, -205),
		Vector3(-148, 0, -18), Vector3(-148, 0, 18),
		Vector3(58, 0, 14), Vector3(-58, 0, -14)
	]
	var trunk_xf: Array[Transform3D] = []
	var canopy_xf: Array[Transform3D] = []
	for i in tree_spots.size():
		var t_pos: Vector3 = tree_spots[i]
		trunk_xf.append(Transform3D(Basis.IDENTITY, t_pos + Vector3(0, 2.0, 0)))
		canopy_xf.append(Transform3D(Basis.IDENTITY, t_pos + Vector3(0, 5.2, 0)))
		var col_body := StaticBody3D.new()
		col_body.name = "TreeCol_%02d" % (i + 1)
		col_body.collision_layer = 1
		col_body.collision_mask = 0
		col_body.position = t_pos + Vector3(0, 2.0, 0)
		var col := CollisionShape3D.new()
		var shp := CylinderShape3D.new()
		shp.radius = 0.36
		shp.height = 4.0
		col.shape = shp
		col_body.add_child(col)
		furn.add_child(col_body)

	_add_multimesh_cyl(furn, "TreeTrunks", 0.36, 4.0, JMats.mat_tree_trunk, trunk_xf, 260.0)
	var mm_can := MultiMesh.new()
	mm_can.transform_format = MultiMesh.TRANSFORM_3D
	mm_can.instance_count = canopy_xf.size()
	var sph := SphereMesh.new()
	sph.radius = 2.6
	sph.height = 3.8
	sph.radial_segments = 10
	sph.rings = 6
	mm_can.mesh = sph
	for i in range(canopy_xf.size()):
		mm_can.set_instance_transform(i, canopy_xf[i])
	var mmi_can := MultiMeshInstance3D.new()
	mmi_can.name = "TreeCanopies"
	mmi_can.multimesh = mm_can
	mmi_can.material_override = JMats.mat_tree_leaf
	mmi_can.visibility_range_end = 280.0
	furn.add_child(mmi_can)

	# Phase 28: Instanced Street Benches, Roadside Bins, and Intersection Signs
	var bench_xf: Array[Transform3D] = [
		Transform3D(Basis.IDENTITY, Vector3(-14.0, 0.35, -13.0)),
		Transform3D(Basis.IDENTITY, Vector3(14.0, 0.35, -13.0)),
		Transform3D(Basis.IDENTITY, Vector3(-14.0, 0.35, 13.0)),
		Transform3D(Basis.IDENTITY, Vector3(14.0, 0.35, 13.0)),
		Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-136.0, 0.35, -28.0)),
		Transform3D(Basis(Vector3.UP, PI * 0.5), Vector3(-136.0, 0.35, -52.0)),
		Transform3D(Basis.IDENTITY, Vector3(68.0, 0.35, 118.0)),
		Transform3D(Basis.IDENTITY, Vector3(256.0, 0.35, 92.0))
	]
	_add_multimesh_box(furn, "StreetBenches", Vector3(2.2, 0.48, 0.65), JMats.mat_wood, bench_xf)

	var bin_xf: Array[Transform3D] = []
	for bx: float in [-140.0, -26.0, 26.0, -13.0, 13.0, 65.0, 253.0]:
		bin_xf.append(Transform3D(Basis.IDENTITY, Vector3(bx, 0.45, -11.5 if bx < 50.0 else 118.0)))
	_add_multimesh_cyl(furn, "RoadsideBins", 0.28, 0.9, JMats.mat_tree_leaf, bin_xf, 160.0)

	var sign_post_xf: Array[Transform3D] = []
	var sign_plate_xf: Array[Transform3D] = []
	for sp: Vector3 in [Vector3(-18.0, 0, -9.5), Vector3(18.0, 0, 9.5), Vector3(-128.0, 0, -9.5), Vector3(9.5, 0, -220.0), Vector3(9.5, 0, 245.0)]:
		sign_post_xf.append(Transform3D(Basis.IDENTITY, sp + Vector3(0, 1.3, 0)))
		sign_plate_xf.append(Transform3D(Basis.IDENTITY, sp + Vector3(0, 2.35, 0)))
	_add_multimesh_cyl(furn, "StreetSignPosts", 0.06, 2.6, JMats.mat_pole, sign_post_xf, 180.0)
	_add_multimesh_box(furn, "StreetSignPlates", Vector3(0.95, 0.65, 0.08), JMats.shop_sign_mats[0], sign_plate_xf)

func _build_landmark_surroundings() -> void:
	var furn := get_node("StreetFurniture")
	# Janak Chowk Plaza 4 Corner Decorative Lantern Pillars
	var pillar_xf: Array[Transform3D] = []
	var cap_xf: Array[Transform3D] = []
	for sx: float in [-14.2, 14.2]:
		for sz: float in [-14.2, 14.2]:
			pillar_xf.append(Transform3D(Basis.IDENTITY, Vector3(sx, 1.1, sz)))
			cap_xf.append(Transform3D(Basis.IDENTITY, Vector3(sx, 2.35, sz)))
	_add_multimesh_box(furn, "ChowkCornerPillars", Vector3(0.65, 2.2, 0.65), JMats.mat_janaki_cream, pillar_xf)
	_add_multimesh_box(furn, "ChowkCornerCaps", Vector3(0.85, 0.32, 0.85), JMats.mat_gold, cap_xf)

	# Dhanush Sagar & Ganga Sagar Ghat Lantern Posts
	var ghat_post_xf: Array[Transform3D] = []
	var ghat_lamp_xf: Array[Transform3D] = []
	for gp: Vector3 in [
		Vector3(38, 0, 128), Vector3(38, 0, 182), Vector3(122, 0, 128), Vector3(122, 0, 182),
		Vector3(215, 0, 98), Vector3(215, 0, 168), Vector3(320, 0, 98), Vector3(320, 0, 168)
	]:
		ghat_post_xf.append(Transform3D(Basis.IDENTITY, gp + Vector3(0, 1.6, 0)))
		ghat_lamp_xf.append(Transform3D(Basis.IDENTITY, gp + Vector3(0, 3.35, 0)))
	_add_multimesh_cyl(furn, "GhatLanternPosts", 0.10, 3.2, JMats.mat_pole, ghat_post_xf, 220.0)
	_add_multimesh_box(furn, "GhatLanternHeads", Vector3(0.38, 0.38, 0.38), JMats.mat_lamp_bulb, ghat_lamp_xf)

	# Janaki Mandir Plaza East Entrance Decorative Planters
	for pz: float in [-50.0, -30.0]:
		_add_box(furn, "JanakiPlanter_%d" % int(absf(pz)), Vector3(-133.5, 0.45, pz), Vector3(1.6, 0.9, 1.6), JMats.mat_mithila_band, true)

func _add_multimesh_cyl(parent: Node3D, node_name: String, radius: float, height: float, mat: Material, xforms: Array[Transform3D], vis_end: float = 0.0) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = xforms.size()
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = height
	cyl.radial_segments = 8
	mm.mesh = cyl
	for i in range(xforms.size()):
		mm.set_instance_transform(i, xforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	if vis_end > 0.0:
		mmi.visibility_range_end = vis_end
	parent.add_child(mmi)

func _build_airport() -> void:
	var ap := Node3D.new()
	ap.name = "JanakpurAirport"
	add_child(ap)

	# Runway (360m x 22m E-W along z = 315, clear of city core and ponds)
	_add_box(ap, "RunwaySurface", Vector3(0, 0.025, 315), Vector3(360, 0.05, 22), JMats.mat_asphalt, false)
	# Taxiway & Apron connecting MainAvenue_NS (x=0) to Runway (z=315)
	_add_box(ap, "TaxiwayConnector", Vector3(0, 0.024, 296), Vector3(14, 0.048, 28), JMats.mat_asphalt, false)
	_add_box(ap, "AirportApron", Vector3(15, 0.024, 282), Vector3(70, 0.048, 22), JMats.mat_asphalt, false)

	# Runway Centerline & Threshold Stripes (MultiMeshInstance3D)
	var rw_marks: Array[Transform3D] = []
	for x in range(-156, 160, 14):
		rw_marks.append(Transform3D(Basis.IDENTITY, Vector3(float(x), 0.055, 315.0)))
	for tz in [-8.0, -5.5, -3.0, 3.0, 5.5, 8.0]:
		rw_marks.append(Transform3D(Basis.IDENTITY, Vector3(-172.0, 0.055, 315.0 + tz)))
		rw_marks.append(Transform3D(Basis.IDENTITY, Vector3(172.0, 0.055, 315.0 + tz)))
	_add_multimesh_box(ap, "RunwayMarkings", Vector3(6.5, 0.01, 0.6), JMats.mat_lane_white, rw_marks)

	# Small Janakpur Airport (JKR) Terminal Building at (-35, 0, 264)
	var term := Node3D.new()
	term.name = "AirportTerminal"
	term.position = Vector3(-35, 0, 264)
	ap.add_child(term)
	_add_box(term, "TerminalBody", Vector3(0, 3.0, 0), Vector3(30, 6.0, 12), JMats.mat_janaki_cream, true)
	_add_box(term, "TerminalRoof", Vector3(0, 6.3, 0), Vector3(31, 0.6, 13), JMats.mat_roof_concrete, false)
	_add_box(term, "TerminalWindows", Vector3(0, 2.6, 6.06), Vector3(22, 2.4, 0.12), JMats.mat_glass, false, 240.0)
	_add_box(term, "TerminalSign", Vector3(0, 4.9, 6.12), Vector3(12, 1.0, 0.16), JMats.shop_sign_mats[4], false, 260.0)
	_add_box(term, "ControlTower", Vector3(11, 8.0, -2), Vector3(5.0, 4.5, 5.0), JMats.mat_janaki_white, true)
	_add_box(term, "TowerCab", Vector3(11, 10.6, -2), Vector3(5.6, 1.6, 5.6), JMats.mat_glass, false, 300.0)

	# 3 Safe Helipads (Airport Apron, Janak Chowk Open Area, Pond Ghats Open Area)
	_add_helipad(ap, "Helipad_Airport", Vector3(35.0, 0.055, 282.0))
	_add_helipad(ap, "Helipad_JanakChowk", Vector3(32.0, 0.03, -48.0))
	_add_helipad(ap, "Helipad_PondGhats", Vector3(175.0, 0.03, 185.0))

func _add_helipad(parent: Node3D, pad_name: String, pos: Vector3) -> void:
	var pad := Node3D.new()
	pad.name = pad_name
	pad.position = pos
	parent.add_child(pad)
	_add_cylinder(pad, "PadBase", Vector3.ZERO, 6.2, 0.05, JMats.mat_curb, false)
	_add_box(pad, "H_Left", Vector3(-1.4, 0.03, 0), Vector3(0.55, 0.02, 4.2), JMats.mat_lane_white, false, 220.0)
	_add_box(pad, "H_Right", Vector3(1.4, 0.03, 0), Vector3(0.55, 0.02, 4.2), JMats.mat_lane_white, false, 220.0)
	_add_box(pad, "H_Cross", Vector3(0, 0.03, 0), Vector3(2.8, 0.02, 0.55), JMats.mat_lane_white, false, 220.0)
