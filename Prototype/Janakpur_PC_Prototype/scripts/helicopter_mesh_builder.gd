extends RefCounted
## Procedural 3D Civilian Helicopter Builder (Phase 24).
## Solid multi-section fuselage, cockpit glass, interior seats, skids,
## 4-blade main rotor, and 2-blade tail rotor using shared materials.

const VehicleMeshBuilder := preload("res://scripts/vehicle_mesh_builder.gd")

static func populate_helicopter(visuals_root: Node3D, main_rotor: Node3D, tail_rotor: Node3D) -> void:
	VehicleMeshBuilder.ensure_shared_materials()
	for c in visuals_root.get_children():
		c.queue_free()
	for c in main_rotor.get_children():
		c.queue_free()
	for c in tail_rotor.get_children():
		c.queue_free()

	var mat_body := VehicleMeshBuilder.make_paint_material(Color(0.16, 0.36, 0.64))
	var mat_accent := VehicleMeshBuilder.make_paint_material(Color(0.95, 0.76, 0.20))
	var mat_nav_red := StandardMaterial3D.new()
	mat_nav_red.albedo_color = Color(0.95, 0.12, 0.12)
	mat_nav_red.emission_enabled = true
	mat_nav_red.emission = Color(1.0, 0.15, 0.15)
	mat_nav_red.emission_energy_multiplier = 1.4

	var mat_nav_green := StandardMaterial3D.new()
	mat_nav_green.albedo_color = Color(0.12, 0.92, 0.28)
	mat_nav_green.emission_enabled = true
	mat_nav_green.emission = Color(0.15, 1.0, 0.30)
	mat_nav_green.emission_energy_multiplier = 1.4

	# 1. Solid Continuous Fuselage + Nose + Engine Housing
	_add_box(visuals_root, "CabinLower", Vector3(0, 0.72, -0.35), Vector3(1.44, 0.56, 2.65), mat_body)
	_add_box(visuals_root, "CabinUpper", Vector3(0, 1.38, -0.05), Vector3(1.36, 0.76, 2.05), mat_body)
	var nose := _add_cyl(visuals_root, "NosePod", Vector3(0, 0.78, -1.65), 0.58, 1.15, mat_body)
	nose.rotation.x = PI * 0.5
	nose.scale = Vector3(1.15, 1.0, 0.78)
	_add_box(visuals_root, "EngineHousing", Vector3(0, 1.88, 0.22), Vector3(0.84, 0.42, 1.65), mat_body)
	_add_box(visuals_root, "AccentStripe_L", Vector3(-0.73, 0.80, -0.35), Vector3(0.03, 0.14, 2.55), mat_accent)
	_add_box(visuals_root, "AccentStripe_R", Vector3(0.73, 0.80, -0.35), Vector3(0.03, 0.14, 2.55), mat_accent)

	# 2. Cockpit Windshield, Side Windows & Interior Seats
	var ws := _add_box(visuals_root, "Windshield", Vector3(0, 1.34, -1.35), Vector3(1.22, 0.68, 0.05), VehicleMeshBuilder.mat_glass)
	ws.rotation.x = deg_to_rad(42.0)
	for sx in [-0.69, 0.69]:
		_add_box(visuals_root, "SideWin_%d" % int(sx * 10), Vector3(sx, 1.36, -0.45), Vector3(0.04, 0.46, 1.25), VehicleMeshBuilder.mat_glass)
	_add_box(visuals_root, "PilotSeat_L", Vector3(-0.30, 1.06, -0.55), Vector3(0.38, 0.48, 0.38), VehicleMeshBuilder.mat_interior)
	_add_box(visuals_root, "PilotSeat_R", Vector3(0.30, 1.06, -0.55), Vector3(0.38, 0.48, 0.38), VehicleMeshBuilder.mat_interior)
	_add_box(visuals_root, "CockpitDash", Vector3(0, 1.08, -1.10), Vector3(1.12, 0.24, 0.32), VehicleMeshBuilder.mat_interior)

	# 3. Tail Boom, Tail Fin & Horizontal Stabilizer
	var tail_boom := _add_cyl(visuals_root, "TailBoom", Vector3(0, 1.18, 2.35), 0.24, 2.95, mat_body)
	tail_boom.rotation.x = PI * 0.5
	_add_box(visuals_root, "TailFin", Vector3(0, 1.56, 3.72), Vector3(0.10, 0.96, 0.62), mat_body)
	_add_box(visuals_root, "TailFinAccent", Vector3(0, 1.92, 3.72), Vector3(0.11, 0.20, 0.58), mat_accent)
	_add_box(visuals_root, "TailHoriz", Vector3(0, 1.18, 3.10), Vector3(1.90, 0.08, 0.44), mat_body)

	# 4. Landing Skids (grounded at y=0.0) + Navigation & Landing Lights
	for sx in [-0.85, 0.85]:
		var skid := _add_cyl(visuals_root, "Skid_%d" % int(sx * 10), Vector3(sx, 0.06, -0.25), 0.055, 3.15, VehicleMeshBuilder.mat_rim)
		skid.rotation.x = PI * 0.5
		for sz in [-1.05, 0.55]:
			var strut := _add_cyl(visuals_root, "SkidStrut_%d_%d" % [int(sx * 10), int(sz * 10)], Vector3(sx * 0.82, 0.28, sz), 0.035, 0.48, VehicleMeshBuilder.mat_rim)
			strut.rotation.z = sx * deg_to_rad(28.0)
	_add_box(visuals_root, "NavLight_Red", Vector3(-0.75, 1.12, 0.45), Vector3(0.08, 0.08, 0.14), mat_nav_red)
	_add_box(visuals_root, "NavLight_Green", Vector3(0.75, 1.12, 0.45), Vector3(0.08, 0.08, 0.14), mat_nav_green)
	_add_cyl(visuals_root, "LandingLight", Vector3(0, 0.54, -1.85), 0.09, 0.05, VehicleMeshBuilder.mat_headlight).rotation.x = PI * 0.5

	# 5. Main Rotor Mast & 4-Blade Main Rotor
	main_rotor.position = Vector3(0, 2.26, -0.10)
	_add_cyl(main_rotor, "RotorMast", Vector3(0, -0.12, 0), 0.09, 0.34, VehicleMeshBuilder.mat_grille)
	_add_cyl(main_rotor, "RotorHub", Vector3(0, 0.04, 0), 0.22, 0.12, VehicleMeshBuilder.mat_chrome)
	_add_box(main_rotor, "MainBlade_X", Vector3(0, 0.06, 0), Vector3(7.6, 0.03, 0.22), VehicleMeshBuilder.mat_grille)
	_add_box(main_rotor, "MainBlade_Z", Vector3(0, 0.06, 0), Vector3(0.22, 0.03, 7.6), VehicleMeshBuilder.mat_grille)

	# 6. Tail Rotor Assembly
	tail_rotor.position = Vector3(0.18, 1.56, 3.72)
	_add_cyl(tail_rotor, "TailHub", Vector3(0, 0, 0), 0.08, 0.14, VehicleMeshBuilder.mat_chrome).rotation.z = PI * 0.5
	_add_box(tail_rotor, "TailBlade", Vector3(0.04, 0, 0), Vector3(0.03, 1.32, 0.12), VehicleMeshBuilder.mat_grille)

	VehicleMeshBuilder._merge_static_parts(visuals_root, [])

static func _add_box(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.name = node_name
	var b := BoxMesh.new()
	b.size = size
	m.mesh = b
	m.material_override = mat
	m.position = pos
	parent.add_child(m)
	return m

static func _add_cyl(parent: Node3D, node_name: String, pos: Vector3, radius: float, height: float, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.name = node_name
	var c := CylinderMesh.new()
	c.top_radius = radius
	c.bottom_radius = radius
	c.height = height
	c.radial_segments = 14
	m.mesh = c
	m.material_override = mat
	m.position = pos
	parent.add_child(m)
	return m
