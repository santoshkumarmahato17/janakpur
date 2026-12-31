extends RefCounted
## Procedural 3D vehicle geometry & shared-material builder for Godot 4.8 Compatibility Renderer.
## Generates lofted, tapered automotive bodies (Sedan, Hatchback, Delivery) with
## wheel arches, detailed alloy wheels, glass windows, interior silhouette, and lights.

static var _mats_initialized: bool = false
static var mat_glass: StandardMaterial3D
static var mat_rubber: StandardMaterial3D
static var mat_rim: StandardMaterial3D
static var mat_bumper: StandardMaterial3D
static var mat_grille: StandardMaterial3D
static var mat_chrome: StandardMaterial3D
static var mat_interior: StandardMaterial3D
static var mat_plate: StandardMaterial3D
static var mat_headlight: StandardMaterial3D
static var mat_indicator: StandardMaterial3D

static func ensure_shared_materials() -> void:
	if _mats_initialized:
		return
	_mats_initialized = true

	mat_glass = StandardMaterial3D.new()
	mat_glass.albedo_color = Color(0.07, 0.11, 0.15, 0.62)
	mat_glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_glass.roughness = 0.08
	mat_glass.metallic = 0.35

	mat_rubber = StandardMaterial3D.new()
	mat_rubber.albedo_color = Color(0.10, 0.10, 0.11)
	mat_rubber.roughness = 0.88

	mat_rim = StandardMaterial3D.new()
	mat_rim.albedo_color = Color(0.76, 0.78, 0.82)
	mat_rim.metallic = 0.82
	mat_rim.roughness = 0.25

	mat_bumper = StandardMaterial3D.new()
	mat_bumper.albedo_color = Color(0.14, 0.15, 0.16)
	mat_bumper.roughness = 0.72

	mat_grille = StandardMaterial3D.new()
	mat_grille.albedo_color = Color(0.08, 0.08, 0.09)
	mat_grille.roughness = 0.65

	mat_chrome = StandardMaterial3D.new()
	mat_chrome.albedo_color = Color(0.85, 0.87, 0.90)
	mat_chrome.metallic = 0.9
	mat_chrome.roughness = 0.18

	mat_interior = StandardMaterial3D.new()
	mat_interior.albedo_color = Color(0.16, 0.16, 0.18)
	mat_interior.roughness = 0.85

	mat_plate = StandardMaterial3D.new()
	mat_plate.albedo_color = Color(0.95, 0.93, 0.84)
	mat_plate.roughness = 0.55

	mat_headlight = StandardMaterial3D.new()
	mat_headlight.albedo_color = Color(1.0, 0.97, 0.84)
	mat_headlight.emission_enabled = true
	mat_headlight.emission = Color(1.0, 0.95, 0.76)
	mat_headlight.emission_energy_multiplier = 1.1

	mat_indicator = StandardMaterial3D.new()
	mat_indicator.albedo_color = Color(0.95, 0.55, 0.08)
	mat_indicator.emission_enabled = true
	mat_indicator.emission = Color(1.0, 0.58, 0.08)
	mat_indicator.emission_energy_multiplier = 0.35

static func make_paint_material(col: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.metallic = 0.35
	m.roughness = 0.28
	return m

static func make_taillight_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.75, 0.08, 0.08)
	m.emission_enabled = true
	m.emission = Color(0.95, 0.08, 0.08)
	m.emission_energy_multiplier = 0.35
	return m

static func make_reverselight_material() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.85, 0.88, 0.92)
	m.emission_enabled = false
	m.emission = Color(1.0, 1.0, 1.0)
	m.emission_energy_multiplier = 1.2
	return m

## Builds a curved/tapered automotive body ArrayMesh from longitudinal stations.
## Each station: [z, y_bot, y_belt, y_top, hw_bot, hw_belt, hw_top]
static func build_lofted_body(stations: Array) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var rings: Array[Array] = []
	for s: Array in stations:
		var z: float = s[0]
		var yb: float = s[1]
		var ym: float = s[2]
		var yt: float = s[3]
		var hwb: float = s[4]
		var hwm: float = s[5]
		var hwt: float = s[6]
		# Closed 8-point cross-section (clockwise when looking from +Z toward -Z)
		var ring: Array[Vector3] = [
			Vector3(-hwb, yb, z),
			Vector3(hwb, yb, z),
			Vector3(hwm, ym, z),
			Vector3(hwt, yt, z),
			Vector3(0.0, yt + 0.035, z), # Subtle roof/hood crown
			Vector3(-hwt, yt, z),
			Vector3(-hwm, ym, z),
			Vector3(-hwb, yb, z)
		]
		rings.append(ring)

	# Loft sides between consecutive stations
	for i in range(rings.size() - 1):
		var r0: Array = rings[i]
		var r1: Array = rings[i + 1]
		for j in range(r0.size() - 1):
			var v00: Vector3 = r0[j]
			var v01: Vector3 = r0[j + 1]
			var v10: Vector3 = r1[j]
			var v11: Vector3 = r1[j + 1]
			_add_quad(st, v00, v01, v11, v10)

	# Front cap (at stations[0], facing -Z)
	_add_cap(st, rings[0], true)
	# Rear cap (at stations[-1], facing +Z)
	_add_cap(st, rings[rings.size() - 1], false)

	st.generate_normals()
	return st.commit()

static func _add_quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> void:
	# Godot SurfaceTool uses clockwise front-face winding
	st.add_vertex(a)
	st.add_vertex(d)
	st.add_vertex(c)
	st.add_vertex(a)
	st.add_vertex(c)
	st.add_vertex(b)

static func _add_cap(st: SurfaceTool, ring: Array, flip: bool) -> void:
	var center := Vector3.ZERO
	for k in range(ring.size() - 1):
		center += (ring[k] as Vector3)
	center /= float(ring.size() - 1)
	for k in range(ring.size() - 1):
		var p0: Vector3 = ring[k]
		var p1: Vector3 = ring[k + 1]
		if flip:
			st.add_vertex(center)
			st.add_vertex(p0)
			st.add_vertex(p1)
		else:
			st.add_vertex(center)
			st.add_vertex(p1)
			st.add_vertex(p0)

static func populate_detailed_vehicle(
		visuals_root: Node3D,
		wheel_nodes: Array[Node3D],
		v_type: String,
		paint_mat: StandardMaterial3D,
		tail_mat: StandardMaterial3D,
		rev_mat: StandardMaterial3D
	) -> Dictionary:
	ensure_shared_materials()

	# Clear any existing placeholder children
	for c in visuals_root.get_children():
		c.queue_free()
	for w in wheel_nodes:
		for c in w.get_children():
			c.queue_free()

	# 1. Sculpted Main Body (3 distinct silhouettes!)
	var stations: Array = []
	var length_half := 2.15
	var wheel_z_f := -1.35
	var wheel_z_r := 1.35
	var mirror_pos := Vector3(0.96, 0.92, -0.58)
	var win_front_z := -0.55
	var win_rear_z := 0.85

	if v_type == "HATCHBACK":
		length_half = 1.78
		wheel_z_f = -1.12
		wheel_z_r = 1.15
		mirror_pos = Vector3(0.91, 0.90, -0.45)
		win_front_z = -0.45
		win_rear_z = 1.25
		stations = [
			[-1.78, 0.25, 0.56, 0.62, 0.78, 0.84, 0.74],
			[-1.55, 0.22, 0.72, 0.78, 0.85, 0.90, 0.82],
			[-0.82, 0.22, 0.84, 0.88, 0.87, 0.92, 0.84],
			[-0.25, 0.22, 0.86, 1.42, 0.87, 0.92, 0.68],
			[0.75,  0.22, 0.88, 1.40, 0.87, 0.92, 0.68],
			[1.48,  0.22, 0.90, 1.32, 0.85, 0.90, 0.66],
			[1.76,  0.26, 0.84, 0.92, 0.78, 0.84, 0.72]
		]
	elif v_type == "DELIVERY":
		length_half = 2.30
		wheel_z_f = -1.45
		wheel_z_r = 1.40
		mirror_pos = Vector3(1.04, 1.12, -1.25)
		win_front_z = -1.55
		win_rear_z = -0.65
		stations = [
			[-2.30, 0.26, 0.78, 0.90, 0.90, 0.96, 0.88],
			[-2.05, 0.24, 0.95, 1.12, 0.93, 0.98, 0.90],
			[-1.45, 0.24, 1.05, 1.72, 0.94, 0.99, 0.84],
			[-0.55, 0.24, 1.06, 1.92, 0.96, 1.01, 0.92],
			[2.15,  0.24, 1.06, 1.92, 0.96, 1.01, 0.92],
			[2.30,  0.28, 1.02, 1.85, 0.92, 0.97, 0.88]
		]
	else:
		# SEDAN (Player default & Traffic Sedan)
		stations = [
			[-2.15, 0.25, 0.56, 0.62, 0.82, 0.88, 0.76],
			[-1.85, 0.22, 0.72, 0.78, 0.88, 0.95, 0.85],
			[-0.90, 0.22, 0.85, 0.89, 0.90, 0.96, 0.86],
			[-0.25, 0.22, 0.87, 1.42, 0.90, 0.96, 0.70],
			[0.72,  0.22, 0.88, 1.40, 0.90, 0.96, 0.70],
			[1.35,  0.22, 0.90, 0.96, 0.89, 0.95, 0.82],
			[2.02,  0.23, 0.88, 0.92, 0.85, 0.91, 0.78],
			[2.15,  0.27, 0.76, 0.82, 0.78, 0.84, 0.74]
		]

	var body_mesh_inst := MeshInstance3D.new()
	body_mesh_inst.name = "SculptedBody"
	body_mesh_inst.mesh = build_lofted_body(stations)
	body_mesh_inst.material_override = paint_mat
	visuals_root.add_child(body_mesh_inst)

	# 2. Front & Rear Plastic Bumpers + Rocker Skirts
	_add_box(visuals_root, "FrontBumper", Vector3(0, 0.30, -length_half + 0.04), Vector3(1.76, 0.22, 0.18), mat_bumper)
	_add_box(visuals_root, "RearBumper", Vector3(0, 0.32, length_half - 0.04), Vector3(1.76, 0.24, 0.18), mat_bumper)
	_add_box(visuals_root, "RockerSkirt_L", Vector3(-0.91, 0.24, 0), Vector3(0.06, 0.10, length_half * 1.15), mat_bumper)
	_add_box(visuals_root, "RockerSkirt_R", Vector3(0.91, 0.24, 0), Vector3(0.06, 0.10, length_half * 1.15), mat_bumper)

	# 3. Front Grille & Neutral Chrome Badge
	var grille_y := 0.52 if v_type != "DELIVERY" else 0.70
	_add_box(visuals_root, "FrontGrille", Vector3(0, grille_y, -length_half - 0.01), Vector3(0.92, 0.22, 0.05), mat_grille)
	_add_box(visuals_root, "GrilleTrim", Vector3(0, grille_y + 0.11, -length_half - 0.02), Vector3(0.96, 0.03, 0.05), mat_chrome)
	_add_box(visuals_root, "FrontBadge", Vector3(0, grille_y + 0.01, -length_half - 0.03), Vector3(0.14, 0.08, 0.04), mat_chrome)

	# 4. Headlights + Front Indicators
	var hl_y := 0.56 if v_type != "DELIVERY" else 0.74
	for sx in [-1.0, 1.0]:
		var side := "L" if sx < 0 else "R"
		_add_box(visuals_root, "HeadlightHousing_" + side, Vector3(sx * 0.68, hl_y, -length_half + 0.02), Vector3(0.36, 0.16, 0.10), mat_grille)
		_add_box(visuals_root, "Headlight_" + side, Vector3(sx * 0.66, hl_y, -length_half - 0.02), Vector3(0.28, 0.11, 0.04), mat_headlight)
		_add_box(visuals_root, "FrontIndicator_" + side, Vector3(sx * 0.83, hl_y - 0.02, -length_half + 0.03), Vector3(0.08, 0.09, 0.08), mat_indicator)

	# 5. Rear Lights (Brake/Tail + Reverse + Rear Indicators)
	var rl_y := 0.74 if v_type != "DELIVERY" else 0.76
	var tail_l: MeshInstance3D
	var tail_r: MeshInstance3D
	var rev_l: MeshInstance3D
	var rev_r: MeshInstance3D
	for sx in [-1.0, 1.0]:
		var side := "L" if sx < 0 else "R"
		_add_box(visuals_root, "TaillightHousing_" + side, Vector3(sx * 0.68, rl_y, length_half - 0.02), Vector3(0.38, 0.16, 0.08), mat_grille)
		var tl := _add_box(visuals_root, "Taillight_" + side, Vector3(sx * 0.66, rl_y + 0.02, length_half + 0.01), Vector3(0.26, 0.09, 0.04), tail_mat)
		var rv := _add_box(visuals_root, "ReverseLight_" + side, Vector3(sx * 0.56, rl_y - 0.04, length_half + 0.01), Vector3(0.12, 0.06, 0.04), rev_mat)
		_add_box(visuals_root, "RearIndicator_" + side, Vector3(sx * 0.82, rl_y - 0.02, length_half + 0.01), Vector3(0.10, 0.08, 0.05), mat_indicator)
		if sx < 0:
			tail_l = tl
			rev_l = rv
		else:
			tail_r = rv
			tail_r = tl
			rev_r = rv

	# 6. Front & Rear Number Plates
	_add_box(visuals_root, "Plate_F", Vector3(0, 0.34, -length_half - 0.05), Vector3(0.46, 0.11, 0.03), mat_plate)
	_add_box(visuals_root, "Plate_R", Vector3(0, 0.52, length_half + 0.03), Vector3(0.46, 0.11, 0.03), mat_plate)

	# 7. Glass Windows (Windshield, Rear Glass, 4 Side Windows)
	if v_type == "DELIVERY":
		var ws := _add_box(visuals_root, "Windshield", Vector3(0, 1.38, -1.72), Vector3(1.64, 0.56, 0.04), mat_glass)
		ws.rotation.x = deg_to_rad(28.0)
		for sx in [-1.0, 1.0]:
			var side := "L" if sx < 0 else "R"
			var sw := _add_box(visuals_root, "SideWindow_F_" + side, Vector3(sx * 0.89, 1.38, -1.12), Vector3(0.04, 0.44, 0.82), mat_glass)
			sw.rotation.z = -sx * deg_to_rad(10.0)
	else:
		var ws := _add_box(visuals_root, "Windshield", Vector3(0, 1.16, -0.61), Vector3(1.36, 0.56, 0.04), mat_glass)
		ws.rotation.x = deg_to_rad(47.0)
		var rg_z := 1.07 if v_type == "SEDAN" else 1.50
		var rg_ang := -44.0 if v_type == "SEDAN" else -26.0
		var rg := _add_box(visuals_root, "RearGlass", Vector3(0, 1.16, rg_z), Vector3(1.34, 0.54, 0.04), mat_glass)
		rg.rotation.x = deg_to_rad(rg_ang)

		for sx in [-1.0, 1.0]:
			var side := "L" if sx < 0 else "R"
			var swf := _add_box(visuals_root, "SideWindow_F_" + side, Vector3(sx * 0.82, 1.13, -0.05), Vector3(0.04, 0.36, 0.70), mat_glass)
			swf.rotation.z = -sx * deg_to_rad(22.0)
			var swr := _add_box(visuals_root, "SideWindow_R_" + side, Vector3(sx * 0.82, 1.13, 0.66 if v_type == "SEDAN" else 0.74), Vector3(0.04, 0.36, 0.60), mat_glass)
			swr.rotation.z = -sx * deg_to_rad(22.0)

	# 8. Four Doors (Handles & Seam Trim) + Side Mirrors
	for sx in [-1.0, 1.0]:
		var side := "L" if sx < 0 else "R"
		# Side mirror
		_add_box(visuals_root, "MirrorArm_" + side, Vector3(sx * (mirror_pos.x - 0.04), mirror_pos.y, mirror_pos.z), Vector3(0.14, 0.05, 0.06), mat_bumper)
		_add_box(visuals_root, "MirrorCap_" + side, Vector3(sx * mirror_pos.x, mirror_pos.y + 0.02, mirror_pos.z + 0.02), Vector3(0.16, 0.10, 0.12), paint_mat)
		# Door handles (front & rear)
		_add_box(visuals_root, "DoorHandle_F_" + side, Vector3(sx * 0.96, 0.76, -0.15 if v_type != "DELIVERY" else -0.90), Vector3(0.04, 0.04, 0.16), mat_chrome)
		if v_type != "DELIVERY":
			_add_box(visuals_root, "DoorHandle_R_" + side, Vector3(sx * 0.96, 0.76, 0.65), Vector3(0.04, 0.04, 0.16), mat_chrome)
			_add_box(visuals_root, "DoorSeam_B_" + side, Vector3(sx * 0.95, 0.60, 0.25), Vector3(0.02, 0.56, 0.02), mat_grille)

	# 9. Wheel Arches (Fender Flares) & Detailed Wheels
	var wheel_coords := [
		Vector3(-0.92, 0.36, wheel_z_f),
		Vector3(0.92, 0.36, wheel_z_f),
		Vector3(-0.92, 0.36, wheel_z_r),
		Vector3(0.92, 0.36, wheel_z_r)
	]
	for idx in range(4):
		var wc: Vector3 = wheel_coords[idx]
		var sx := -1.0 if wc.x < 0 else 1.0
		# Wheel arch trim above each wheel
		_add_box(visuals_root, "WheelArch_%d" % idx, Vector3(sx * 0.94, 0.72, wc.z), Vector3(0.08, 0.05, 0.76), mat_bumper)
		if idx < wheel_nodes.size():
			var wn := wheel_nodes[idx]
			wn.position = wc
			_build_wheel_mesh(wn, sx)

	# 10. Interior Silhouette (Dashboard, Steering Wheel, Front & Rear Seats)
	var dash_z := -0.78 if v_type != "DELIVERY" else -1.55
	_add_box(visuals_root, "Dashboard", Vector3(0, 0.88, dash_z), Vector3(1.36, 0.24, 0.36), mat_interior)
	var sw_mesh := _add_cylinder(visuals_root, "SteeringWheel", Vector3(-0.34, 0.96, dash_z + 0.22), 0.16, 0.04, mat_interior)
	sw_mesh.rotation.x = deg_to_rad(65.0)
	_add_box(visuals_root, "Seat_FL", Vector3(-0.36, 0.84, -0.05 if v_type != "DELIVERY" else -1.05), Vector3(0.46, 0.62, 0.42), mat_interior)
	_add_box(visuals_root, "Seat_FR", Vector3(0.36, 0.84, -0.05 if v_type != "DELIVERY" else -1.05), Vector3(0.46, 0.62, 0.42), mat_interior)
	if v_type != "DELIVERY":
		_add_box(visuals_root, "RearBench", Vector3(0, 0.82, 0.68), Vector3(1.22, 0.54, 0.44), mat_interior)

	return {
		"taillight_l": tail_l,
		"taillight_r": tail_r,
		"reverselight_l": rev_l,
		"reverselight_r": rev_r
	}

static func _build_wheel_mesh(wheel_node: Node3D, side_sign: float) -> void:
	var spin_hub := Node3D.new()
	spin_hub.name = "SpinHub"
	wheel_node.add_child(spin_hub)

	# Rubber tire
	var tire := MeshInstance3D.new()
	tire.name = "Tire"
	var tire_cyl := CylinderMesh.new()
	tire_cyl.top_radius = 0.36
	tire_cyl.bottom_radius = 0.36
	tire_cyl.height = 0.24
	tire_cyl.radial_segments = 20
	tire.mesh = tire_cyl
	tire.material_override = mat_rubber
	tire.rotation.z = PI * 0.5
	spin_hub.add_child(tire)

	# Metallic alloy rim disc
	var rim := MeshInstance3D.new()
	rim.name = "AlloyRim"
	var rim_cyl := CylinderMesh.new()
	rim_cyl.top_radius = 0.22
	rim_cyl.bottom_radius = 0.22
	rim_cyl.height = 0.255
	rim_cyl.radial_segments = 16
	rim.mesh = rim_cyl
	rim.material_override = mat_rim
	rim.rotation.z = PI * 0.5
	spin_hub.add_child(rim)

	# Center hubcap + 5-spoke star detail on outer face
	var hub := MeshInstance3D.new()
	hub.name = "HubCap"
	var hub_cyl := CylinderMesh.new()
	hub_cyl.top_radius = 0.06
	hub_cyl.bottom_radius = 0.06
	hub_cyl.height = 0.27
	hub_cyl.radial_segments = 10
	hub.mesh = hub_cyl
	hub.material_override = mat_chrome
	hub.rotation.z = PI * 0.5
	spin_hub.add_child(hub)

	for s in range(5):
		var spoke := MeshInstance3D.new()
		spoke.name = "Spoke_%d" % s
		var spoke_box := BoxMesh.new()
		spoke_box.size = Vector3(0.03, 0.36, 0.04)
		spoke.mesh = spoke_box
		spoke.material_override = mat_chrome
		spoke.position = Vector3(side_sign * 0.125, 0, 0)
		spoke.rotation.x = float(s) * (TAU / 5.0)
		spin_hub.add_child(spoke)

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

static func _add_cylinder(parent: Node3D, node_name: String, pos: Vector3, radius: float, height: float, mat: Material) -> MeshInstance3D:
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
