extends RefCounted
## Procedural 3D Single-Engine Civilian Aircraft Builder (Phase 23).
## Original lightweight geometry using shared materials and merged static parts.

const VehicleMeshBuilder := preload("res://scripts/vehicle_mesh_builder.gd")

static func populate_airplane(visuals_root: Node3D, prop_pivot: Node3D) -> void:
	VehicleMeshBuilder.ensure_shared_materials()
	for c in visuals_root.get_children():
		c.queue_free()
	for c in prop_pivot.get_children():
		c.queue_free()

	var mat_body := VehicleMeshBuilder.make_paint_material(Color(0.95, 0.94, 0.90))
	var mat_stripe := VehicleMeshBuilder.make_paint_material(Color(0.76, 0.16, 0.18))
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

	# 1. Solid Multi-Section Fuselage (Nose Cowling, Cabin, Tapered Tail Boom, Tail Cone)
	var nose_cowl := _add_cyl(visuals_root, "NoseCowling", Vector3(0, 1.05, -2.65), 0.44, 1.75, mat_body)
	nose_cowl.rotation.x = PI * 0.5
	nose_cowl.scale = Vector3(1.0, 1.0, 0.85)
	_add_box(visuals_root, "CabinLower", Vector3(0, 0.96, -0.45), Vector3(1.16, 0.56, 2.75), mat_body)
	_add_box(visuals_root, "CabinRoof", Vector3(0, 1.56, -0.35), Vector3(1.10, 0.14, 2.15), mat_body)
	_add_box(visuals_root, "CabinRearBulkhead", Vector3(0, 1.24, 0.80), Vector3(1.08, 0.62, 0.35), mat_body)
	var tail_boom := _add_cyl(visuals_root, "TailBoom", Vector3(0, 1.08, 2.15), 0.30, 2.65, mat_body)
	tail_boom.rotation.x = PI * 0.5
	tail_boom.scale = Vector3(0.85, 1.0, 1.0)
	var tail_cone := _add_cyl(visuals_root, "TailCone", Vector3(0, 1.12, 3.45), 0.14, 0.55, mat_body)
	tail_cone.rotation.x = PI * 0.5

	# Fuselage accent stripes + nose cowling grille + landing light
	for sx in [-0.63, 0.63]:
		_add_box(visuals_root, "FuseStripe_%d" % int(sx * 10), Vector3(sx, 1.05, 0.2), Vector3(0.03, 0.12, 4.4), mat_stripe)
	_add_box(visuals_root, "EngineIntake", Vector3(0, 0.92, -3.56), Vector3(0.42, 0.16, 0.08), VehicleMeshBuilder.mat_grille)
	_add_cyl(visuals_root, "LandingLight", Vector3(0, 0.80, -3.56), 0.09, 0.05, VehicleMeshBuilder.mat_headlight).rotation.x = PI * 0.5

	# 2. Cockpit Windshield, Side Windows & Interior Seats
	var ws := _add_box(visuals_root, "Windshield", Vector3(0, 1.46, -1.68), Vector3(0.94, 0.46, 0.04), VehicleMeshBuilder.mat_glass)
	ws.rotation.x = deg_to_rad(52.0)
	for sx in [-0.56, 0.56]:
		_add_box(visuals_root, "SideWindow_%d" % int(sx * 10), Vector3(sx, 1.38, -0.45), Vector3(0.04, 0.34, 1.45), VehicleMeshBuilder.mat_glass)
	_add_box(visuals_root, "PilotSeat_L", Vector3(-0.24, 1.06, -0.65), Vector3(0.36, 0.46, 0.36), VehicleMeshBuilder.mat_interior)
	_add_box(visuals_root, "PilotSeat_R", Vector3(0.24, 1.06, -0.65), Vector3(0.36, 0.46, 0.36), VehicleMeshBuilder.mat_interior)
	_add_box(visuals_root, "CockpitDash", Vector3(0, 1.20, -1.25), Vector3(0.92, 0.22, 0.28), VehicleMeshBuilder.mat_interior)

	# 3. High Left & Right Wings + Struts + Navigation Lights
	_add_box(visuals_root, "MainWing", Vector3(0, 1.66, -0.25), Vector3(10.4, 0.14, 1.48), mat_body)
	_add_box(visuals_root, "WingTipTrim_L", Vector3(-5.10, 1.67, -0.25), Vector3(0.26, 0.15, 1.42), mat_stripe)
	_add_box(visuals_root, "WingTipTrim_R", Vector3(5.10, 1.67, -0.25), Vector3(0.26, 0.15, 1.42), mat_stripe)
	for sx in [-1.0, 1.0]:
		var strut := _add_cyl(visuals_root, "WingStrut_%d" % int(sx), Vector3(sx * 1.65, 1.18, -0.20), 0.032, 2.35, VehicleMeshBuilder.mat_rim)
		strut.rotation.z = sx * deg_to_rad(64.0)
	_add_box(visuals_root, "NavLight_Red", Vector3(-5.24, 1.66, -0.25), Vector3(0.10, 0.09, 0.18), mat_nav_red)
	_add_box(visuals_root, "NavLight_Green", Vector3(5.24, 1.66, -0.25), Vector3(0.10, 0.09, 0.18), mat_nav_green)

	# 4. Horizontal & Vertical Stabilizers
	_add_box(visuals_root, "HorizStab", Vector3(0, 1.16, 3.20), Vector3(3.55, 0.10, 0.85), mat_body)
	_add_box(visuals_root, "VertStab", Vector3(0, 1.68, 3.12), Vector3(0.10, 1.12, 0.96), mat_body)
	_add_box(visuals_root, "TailStripe", Vector3(0, 1.98, 3.16), Vector3(0.11, 0.24, 0.84), mat_stripe)

	# 5. Tricycle Landing Gear (Main Wheels + Nose Wheel grounded at y=0)
	for sx in [-0.95, 0.95]:
		var gear_strut := _add_cyl(visuals_root, "MainGearStrut_%d" % int(sx * 10), Vector3(sx * 0.78, 0.50, 0.20), 0.04, 0.62, VehicleMeshBuilder.mat_rim)
		gear_strut.rotation.z = sx * deg_to_rad(32.0)
		var tire := _add_cyl(visuals_root, "MainTire_%d" % int(sx * 10), Vector3(sx, 0.28, 0.20), 0.28, 0.18, VehicleMeshBuilder.mat_rubber)
		tire.rotation.z = PI * 0.5
		var hub := _add_cyl(visuals_root, "MainHub_%d" % int(sx * 10), Vector3(sx, 0.28, 0.20), 0.15, 0.20, VehicleMeshBuilder.mat_rim)
		hub.rotation.z = PI * 0.5

	_add_cyl(visuals_root, "NoseGearStrut", Vector3(0, 0.50, -2.55), 0.035, 0.58, VehicleMeshBuilder.mat_rim)
	var nose_tire := _add_cyl(visuals_root, "NoseTire", Vector3(0, 0.22, -2.55), 0.22, 0.14, VehicleMeshBuilder.mat_rubber)
	nose_tire.rotation.z = PI * 0.5
	var nose_hub := _add_cyl(visuals_root, "NoseHub", Vector3(0, 0.22, -2.55), 0.11, 0.16, VehicleMeshBuilder.mat_rim)
	nose_hub.rotation.z = PI * 0.5

	# 6. Nose Spinner & 2-Blade Propeller on PropPivot
	prop_pivot.position = Vector3(0, 1.05, -3.72)
	var spinner := _add_cyl(prop_pivot, "PropSpinner", Vector3(0, 0, -0.06), 0.16, 0.28, VehicleMeshBuilder.mat_chrome)
	spinner.rotation.x = PI * 0.5
	_add_box(prop_pivot, "PropBlade", Vector3(0, 0, 0), Vector3(1.88, 0.12, 0.03), VehicleMeshBuilder.mat_grille)
	_add_box(prop_pivot, "PropTip_L", Vector3(-0.90, 0, 0), Vector3(0.12, 0.12, 0.035), mat_stripe)
	_add_box(prop_pivot, "PropTip_R", Vector3(0.90, 0, 0), Vector3(0.12, 0.12, 0.035), mat_stripe)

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
