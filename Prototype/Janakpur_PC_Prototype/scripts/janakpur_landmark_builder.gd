extends RefCounted
## Detailed placeholder landmark & pond builder for Janakpur (Phase 10).
## Preserves exact world coordinates and node names from Phase 6 while upgrading
## architectural silhouettes, pillars, domes, pagoda roofs, ghats, and railings.

const JMats := preload("res://scripts/janakpur_materials.gd")

static func build_all_landmarks(landmarks_root: Node3D) -> void:
	JMats.ensure_initialized()
	_build_janaki_mandir(landmarks_root)
	_build_vivah_mandap(landmarks_root)
	_build_ram_mandir(landmarks_root)
	_build_pond(landmarks_root, "DhanushSagar", Vector3(80, 0, 155), Vector2(85, 60))
	_build_pond(landmarks_root, "GangaSagar", Vector3(268, 0, 133), Vector2(105, 72))
	_build_janak_chowk(landmarks_root)

static func _build_janaki_mandir(parent: Node3D) -> void:
	# Inspired by Janaki Mandir's white/cream Rajput-Mughal palace-temple silhouette
	var jm := Node3D.new()
	jm.name = "JanakiMandir"
	jm.position = Vector3(-179, 0, -100)
	parent.add_child(jm)

	# Stepped plinth + south entrance stairs
	_add_box(jm, "BasePlinth", Vector3(0, 0.9, 0), Vector3(64, 1.8, 52), JMats.mat_janaki_cream, true)
	_add_box(jm, "SouthSteps_1", Vector3(0, 0.3, 27.2), Vector3(18, 0.6, 2.4), JMats.mat_plaza, true)
	_add_box(jm, "SouthSteps_2", Vector3(0, 0.9, 25.8), Vector3(16, 0.6, 2.0), JMats.mat_plaza, true)

	# Main lower palace tier + upper gallery tier
	_add_box(jm, "LowerPalace", Vector3(0, 6.2, 0), Vector3(56, 8.8, 44), JMats.mat_janaki_white, true)
	_add_box(jm, "Cornice_Lower", Vector3(0, 10.8, 0), Vector3(57.4, 0.5, 45.4), JMats.mat_gold, false)
	_add_box(jm, "MithilaFrieze", Vector3(0, 11.4, 0), Vector3(56.4, 0.8, 44.4), JMats.mat_mithila_band, false)
	_add_box(jm, "UpperGallery", Vector3(0, 14.2, 0), Vector3(40, 4.8, 30), JMats.mat_janaki_white, true)
	_add_box(jm, "Cornice_Upper", Vector3(0, 16.8, 0), Vector3(41.2, 0.45, 31.2), JMats.mat_gold, false)

	# Repeated front & back facade colonnade pillars + decorative window recesses (MultiMesh!)
	var pillar_xf: Array[Transform3D] = []
	for x in [-22.0, -16.5, -11.0, -5.5, 5.5, 11.0, 16.5, 22.0]:
		pillar_xf.append(Transform3D(Basis.IDENTITY, Vector3(x, 6.2, 22.3)))
		pillar_xf.append(Transform3D(Basis.IDENTITY, Vector3(x, 6.2, -22.3)))
	for z in [-16.0, -8.0, 0.0, 8.0, 16.0]:
		pillar_xf.append(Transform3D(Basis.IDENTITY, Vector3(-28.3, 6.2, z)))
		pillar_xf.append(Transform3D(Basis.IDENTITY, Vector3(28.3, 6.2, z)))
	_add_multimesh_cyl(jm, "FacadePillars", 0.45, 8.6, JMats.mat_janaki_cream, pillar_xf)

	# Decorative upper windows & projecting balconies
	for x in [-14.0, -7.0, 7.0, 14.0]:
		_add_box(jm, "Balcony_S_%d" % int(x), Vector3(x, 12.2, 15.6), Vector3(3.6, 0.6, 1.4), JMats.mat_janaki_cream, false)
		_add_box(jm, "Window_S_%d" % int(x), Vector3(x, 14.2, 15.1), Vector3(2.0, 2.6, 0.25), JMats.mat_glass, false)

	# Central drum, curved dome, and gold Kalash spire + 2 flanking mid-domes
	_add_cyl(jm, "CentralDrum", Vector3(0, 18.2, 0), 8.2, 2.8, JMats.mat_janaki_white, false)
	_add_sphere(jm, "CentralDome", Vector3(0, 19.8, 0), 7.8, JMats.mat_janaki_white)
	_add_cyl(jm, "CentralSpire", Vector3(0, 25.2, 0), 0.7, 3.6, JMats.mat_gold, false)
	for sx in [-12.5, 12.5]:
		_add_cyl(jm, "SideDrum", Vector3(sx, 17.6, 0), 3.4, 1.8, JMats.mat_janaki_cream, false)
		_add_sphere(jm, "SideDome", Vector3(sx, 18.5, 0), 3.2, JMats.mat_janaki_white)
		_add_cyl(jm, "SideSpire", Vector3(sx, 21.8, 0), 0.35, 1.8, JMats.mat_gold, false)

	# Four corner towers (chhatri turrets)
	for cx in [-25.5, 25.5]:
		for cz in [-19.5, 19.5]:
			_add_cyl(jm, "CornerTower", Vector3(cx, 12.8, cz), 3.2, 8.2, JMats.mat_janaki_white, false)
			_add_sphere(jm, "TowerDome", Vector3(cx, 17.0, cz), 3.0, JMats.mat_janaki_cream)
			_add_cyl(jm, "TowerSpire", Vector3(cx, 20.2, cz), 0.35, 1.8, JMats.mat_gold, false)

	# Ornate South Entrance Gate + Marigold/Crimson flower festoon accents
	_add_box(jm, "EntranceGate", Vector3(0, 6.4, 23.6), Vector3(13.0, 9.6, 4.2), JMats.mat_janaki_cream, true)
	_add_box(jm, "GateArchRecess", Vector3(0, 4.8, 25.6), Vector3(6.8, 6.2, 0.5), JMats.mat_wood, false)
	_add_box(jm, "GateGarland_1", Vector3(0, 8.4, 25.85), Vector3(8.5, 0.5, 0.35), JMats.mat_marigold, false)
	_add_box(jm, "GateGarland_2", Vector3(0, 7.9, 25.85), Vector3(7.5, 0.35, 0.35), JMats.mat_crimson, false)

static func _build_vivah_mandap(parent: Node3D) -> void:
	var vm := Node3D.new()
	vm.name = "VivahMandap"
	vm.position = Vector3(-215, 0, -70)
	parent.add_child(vm)

	# Raised stepped platform
	_add_box(vm, "Plinth_1", Vector3(0, 0.5, 0), Vector3(24, 1.0, 24), JMats.mat_plaza, true)
	_add_box(vm, "Plinth_2", Vector3(0, 1.25, 0), Vector3(20, 0.6, 20), JMats.mat_janaki_cream, true)
	_add_box(vm, "SouthSteps", Vector3(0, 0.4, 12.6), Vector3(8, 0.8, 1.8), JMats.mat_plaza, true)

	# 8 decorative pillars around perimeter
	for p: Vector3 in [
		Vector3(-8, 4.8, -8), Vector3(0, 4.8, -8), Vector3(8, 4.8, -8),
		Vector3(-8, 4.8, 0), Vector3(8, 4.8, 0),
		Vector3(-8, 4.8, 8), Vector3(8, 4.8, 8)
	]:
		_add_cyl(vm, "Pillar", p, 0.55, 6.6, JMats.mat_janaki_white, true)

	# Festive garland trim + multi-level pavilion roof + dome & gold finial
	_add_box(vm, "MandapFrieze", Vector3(0, 8.2, 0), Vector3(19.5, 0.6, 19.5), JMats.mat_mithila_band, false)
	_add_box(vm, "GarlandTrim", Vector3(0, 7.6, 9.8), Vector3(16.0, 0.4, 0.35), JMats.mat_marigold, false)
	_add_box(vm, "RoofTier1", Vector3(0, 9.1, 0), Vector3(21, 1.2, 21), JMats.mat_gold, true)
	_add_box(vm, "RoofTier2", Vector3(0, 10.6, 0), Vector3(14, 1.8, 14), JMats.mat_janaki_white, false)
	_add_sphere(vm, "MandapDome", Vector3(0, 12.0, 0), 4.2, JMats.mat_janaki_cream)
	_add_cyl(vm, "MandapFinial", Vector3(0, 16.4, 0), 0.45, 2.2, JMats.mat_gold, false)

static func _build_ram_mandir(parent: Node3D) -> void:
	# Traditional red/terracotta Nepali multi-tiered pagoda silhouette
	var rm := Node3D.new()
	rm.name = "RamMandir"
	rm.position = Vector3(99, 0, 66)
	parent.add_child(rm)

	_add_box(rm, "PagodaPlinth", Vector3(0, 0.9, 0), Vector3(28, 1.8, 28), JMats.mat_ghat, true)
	_add_box(rm, "EntranceSteps", Vector3(0, 0.45, 14.8), Vector3(8, 0.9, 2.0), JMats.mat_plaza, true)

	# Brick-red sanctum + carved wood pillars & entrance
	_add_box(rm, "SanctumBase", Vector3(0, 4.8, 0), Vector3(16.5, 6.0, 16.5), JMats.mat_brick_red, true)
	_add_box(rm, "EntranceDoor", Vector3(0, 3.8, 8.35), Vector3(3.6, 4.2, 0.35), JMats.mat_wood, false)
	_add_box(rm, "TempleGarland", Vector3(0, 6.0, 8.5), Vector3(5.0, 0.4, 0.3), JMats.mat_marigold, false)
	for px in [-6.5, -3.2, 3.2, 6.5]:
		_add_box(rm, "WoodPillar_%d" % int(px * 10), Vector3(px, 4.8, 8.45), Vector3(0.45, 5.8, 0.45), JMats.mat_wood, false)

	# 3-tiered flared pagoda roofs + upper sanctum + windows + gold gajur
	_add_box(rm, "RoofTier1", Vector3(0, 8.3, 0), Vector3(23, 1.2, 23), JMats.mat_pagoda_roof, true)
	_add_box(rm, "RoofEdge1", Vector3(0, 7.8, 0), Vector3(23.6, 0.35, 23.6), JMats.mat_gold, false)
	_add_box(rm, "UpperSanctum", Vector3(0, 10.6, 0), Vector3(11.5, 3.4, 11.5), JMats.mat_brick_red, true)
	_add_box(rm, "Window_Front", Vector3(0, 10.6, 5.85), Vector3(2.4, 1.8, 0.25), JMats.mat_wood, false)
	_add_box(rm, "RoofTier2", Vector3(0, 12.8, 0), Vector3(17.5, 1.1, 17.5), JMats.mat_pagoda_roof, false)
	_add_box(rm, "TopSanctum", Vector3(0, 14.3, 0), Vector3(7.0, 2.0, 7.0), JMats.mat_brick_red, false)
	_add_box(rm, "RoofTier3", Vector3(0, 15.8, 0), Vector3(11.5, 1.0, 11.5), JMats.mat_pagoda_roof, false)
	_add_cyl(rm, "PagodaGajur", Vector3(0, 17.8, 0), 0.65, 2.8, JMats.mat_gold, false)

static func _build_pond(parent: Node3D, pond_name: String, pos: Vector3, dims: Vector2) -> void:
	var pond := Node3D.new()
	pond.name = pond_name
	pond.position = pos
	parent.add_child(pond)

	var w := dims.x
	var d := dims.y
	_add_box(pond, "WaterSurface", Vector3(0, 0.04, 0), Vector3(w, 0.08, d), JMats.mat_water, true)

	# 3-step stone ghats leading down to water on all 4 sides
	for step_i in range(3):
		var y_h := 0.24 * float(step_i + 1)
		var g_w := 2.2
		var off := float(step_i) * g_w + g_w * 0.5
		_add_box(pond, "Ghat_N_%d" % step_i, Vector3(0, y_h * 0.5, -d * 0.5 - off), Vector3(w + off * 2.0, y_h, g_w), JMats.mat_ghat, true)
		_add_box(pond, "Ghat_S_%d" % step_i, Vector3(0, y_h * 0.5, d * 0.5 + off), Vector3(w + off * 2.0, y_h, g_w), JMats.mat_ghat, true)
		_add_box(pond, "Ghat_W_%d" % step_i, Vector3(-w * 0.5 - off, y_h * 0.5, 0), Vector3(g_w, y_h, d), JMats.mat_ghat, true)
		_add_box(pond, "Ghat_E_%d" % step_i, Vector3(w * 0.5 + off, y_h * 0.5, 0), Vector3(g_w, y_h, d), JMats.mat_ghat, true)

	# Perimeter railing posts via MultiMeshInstance3D along outer ghat edge
	var rail_xf: Array[Transform3D] = []
	var outer_x := w * 0.5 + 6.4
	var outer_z := d * 0.5 + 6.4
	for x in range(int(-outer_x), int(outer_x) + 1, 6):
		rail_xf.append(Transform3D(Basis.IDENTITY, Vector3(float(x), 1.15, -outer_z)))
		rail_xf.append(Transform3D(Basis.IDENTITY, Vector3(float(x), 1.15, outer_z)))
	for z in range(int(-outer_z), int(outer_z) + 1, 6):
		rail_xf.append(Transform3D(Basis.IDENTITY, Vector3(-outer_x, 1.15, float(z))))
		rail_xf.append(Transform3D(Basis.IDENTITY, Vector3(outer_x, 1.15, float(z))))
	_add_multimesh_cyl(pond, "GhatRailingPosts", 0.08, 0.9, JMats.mat_railing, rail_xf)

	# Top rails
	_add_box(pond, "RailTop_N", Vector3(0, 1.55, -outer_z), Vector3(outer_x * 2.0, 0.08, 0.08), JMats.mat_railing, false)
	_add_box(pond, "RailTop_S", Vector3(0, 1.55, outer_z), Vector3(outer_x * 2.0, 0.08, 0.08), JMats.mat_railing, false)
	_add_box(pond, "RailTop_W", Vector3(-outer_x, 1.55, 0), Vector3(0.08, 0.08, outer_z * 2.0), JMats.mat_railing, false)
	_add_box(pond, "RailTop_E", Vector3(outer_x, 1.55, 0), Vector3(0.08, 0.08, outer_z * 2.0), JMats.mat_railing, false)

	# Corner Diya lamp pedestals
	for cx in [-outer_x + 1.0, outer_x - 1.0]:
		for cz in [-outer_z + 1.0, outer_z - 1.0]:
			_add_cyl(pond, "DiyaPedestal", Vector3(cx, 1.35, cz), 0.45, 1.3, JMats.mat_janaki_cream, false)
			_add_cyl(pond, "DiyaFlameCap", Vector3(cx, 2.1, cz), 0.28, 0.25, JMats.mat_gold, false)

static func _build_janak_chowk(parent: Node3D) -> void:
	var jc := Node3D.new()
	jc.name = "JanakChowk"
	jc.position = Vector3(0, 0, 0)
	parent.add_child(jc)
	_add_cyl(jc, "ChowkBase_1", Vector3(0, 0.3, 0), 4.6, 0.6, JMats.mat_ghat, true)
	_add_cyl(jc, "ChowkBase_2", Vector3(0, 0.8, 0), 3.2, 0.5, JMats.mat_janaki_cream, true)
	_add_cyl(jc, "MithilaRing", Vector3(0, 1.3, 0), 2.0, 0.5, JMats.mat_mithila_band, true)
	_add_cyl(jc, "ChowkPillar", Vector3(0, 3.6, 0), 1.15, 4.2, JMats.mat_janaki_white, true)
	_add_cyl(jc, "ChowkCap", Vector3(0, 6.0, 0), 1.6, 0.8, JMats.mat_gold, false)
	_add_sphere(jc, "ChowkFinial", Vector3(0, 6.8, 0), 0.65, JMats.mat_gold)

static func _add_box(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, mat: Material, with_col: bool) -> Node3D:
	var container: Node3D
	if with_col:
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
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	m.material_override = mat
	container.add_child(m)
	parent.add_child(container)
	return container

static func _add_cyl(parent: Node3D, node_name: String, pos: Vector3, radius: float, height: float, mat: Material, with_col: bool) -> Node3D:
	var container: Node3D
	if with_col:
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
	var m := MeshInstance3D.new()
	var c := CylinderMesh.new()
	c.top_radius = radius
	c.bottom_radius = radius
	c.height = height
	c.radial_segments = 14
	m.mesh = c
	m.material_override = mat
	container.add_child(m)
	parent.add_child(container)
	return container

static func _add_sphere(parent: Node3D, node_name: String, pos: Vector3, radius: float, mat: Material) -> void:
	var m := MeshInstance3D.new()
	m.name = node_name
	m.position = pos
	var s := SphereMesh.new()
	s.radius = radius
	s.height = radius * 1.4
	s.radial_segments = 16
	s.rings = 8
	m.mesh = s
	m.material_override = mat
	parent.add_child(m)

static func _add_multimesh_cyl(parent: Node3D, node_name: String, radius: float, height: float, mat: Material, xforms: Array[Transform3D]) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = xforms.size()
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius
	cyl.bottom_radius = radius
	cyl.height = height
	cyl.radial_segments = 10
	mm.mesh = cyl
	for i in range(xforms.size()):
		mm.set_instance_transform(i, xforms[i])
	var mmi := MultiMeshInstance3D.new()
	mmi.name = node_name
	mmi.multimesh = mm
	mmi.material_override = mat
	mmi.visibility_range_end = 175.0
	parent.add_child(mmi)
