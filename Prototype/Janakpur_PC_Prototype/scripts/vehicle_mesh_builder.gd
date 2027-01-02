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
static var mat_emerg_taillight: StandardMaterial3D
static var mat_emerg_reverselight: StandardMaterial3D

static var _loft_mesh_cache: Dictionary = {}
static var _wheel_tire_cache: Dictionary = {}
static var _wheel_rim_cache: Dictionary = {}
static var _emerg_paint_cache: Dictionary = {}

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

	mat_emerg_taillight = make_taillight_material()
	mat_emerg_reverselight = make_reverselight_material()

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

static func build_lofted_body_cached(cache_key: String, stations: Array) -> ArrayMesh:
	if _loft_mesh_cache.has(cache_key):
		return _loft_mesh_cache[cache_key] as ArrayMesh
	var m := build_lofted_body(stations)
	_loft_mesh_cache[cache_key] = m
	return m

static func _get_cached_paint_mat(col: Color) -> StandardMaterial3D:
	var key := col.to_html(false)
	if _emerg_paint_cache.has(key):
		return _emerg_paint_cache[key] as StandardMaterial3D
	var m := make_paint_material(col)
	_emerg_paint_cache[key] = m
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
	body_mesh_inst.mesh = build_lofted_body_cached(v_type, stations)
	body_mesh_inst.material_override = paint_mat
	body_mesh_inst.visibility_range_end = 300.0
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

	# 10. Detailed Interior (Dashboard, Instrument Cluster, Steering Wheel, Rear-View Mirror, Door Panels, Seats)
	var dash_z := -0.78 if v_type != "DELIVERY" else -1.55
	_add_box(visuals_root, "Dashboard", Vector3(0, 0.88, dash_z), Vector3(1.36, 0.24, 0.36), mat_interior)
	_add_box(visuals_root, "InstrumentCluster", Vector3(-0.34, 1.07, dash_z + 0.14), Vector3(0.38, 0.10, 0.06), mat_bumper)
	_add_box(visuals_root, "InstrumentHood", Vector3(-0.34, 1.125, dash_z + 0.15), Vector3(0.38, 0.015, 0.08), mat_bumper)

	var dial_mat := StandardMaterial3D.new()
	dial_mat.albedo_color = Color(0.12, 0.72, 0.92)
	dial_mat.emission_enabled = true
	dial_mat.emission = Color(0.15, 0.78, 0.98)
	dial_mat.emission_energy_multiplier = 1.15
	var speedo_dial := _add_box(visuals_root, "SpeedoDial", Vector3(-0.42, 1.075, dash_z + 0.185), Vector3(0.11, 0.075, 0.02), dial_mat)
	var rpm_dial := _add_box(visuals_root, "RpmDial", Vector3(-0.26, 1.075, dash_z + 0.185), Vector3(0.11, 0.075, 0.02), dial_mat)
	var needle := _add_box(visuals_root, "SpeedoNeedle", Vector3(-0.42, 1.075, dash_z + 0.198), Vector3(0.012, 0.055, 0.01), mat_emerg_taillight)

	var sw_mesh := _add_cylinder(visuals_root, "SteeringWheel", Vector3(-0.34, 0.87, dash_z + 0.25), 0.12, 0.032, mat_interior)
	sw_mesh.rotation.x = deg_to_rad(68.0)
	_add_box(visuals_root, "RearViewMirror", Vector3(0, 1.32, dash_z + 0.10), Vector3(0.22, 0.06, 0.04), mat_bumper)
	for sx in [-1.0, 1.0]:
		_add_box(visuals_root, "DoorPanel_%d" % int(sx), Vector3(sx * 0.82, 0.74, -0.05 if v_type != "DELIVERY" else -1.0), Vector3(0.06, 0.34, 1.1), mat_bumper)
	_add_box(visuals_root, "Seat_FL", Vector3(-0.36, 0.84, -0.05 if v_type != "DELIVERY" else -1.05), Vector3(0.46, 0.62, 0.42), mat_interior)
	_add_box(visuals_root, "Seat_FR", Vector3(0.36, 0.84, -0.05 if v_type != "DELIVERY" else -1.05), Vector3(0.46, 0.62, 0.42), mat_interior)
	if v_type != "DELIVERY":
		_add_box(visuals_root, "RearBench", Vector3(0, 0.82, 0.68), Vector3(1.22, 0.54, 0.44), mat_interior)

	# Separate Turn Indicator Meshes (Left & Right)
	var ind_l_mat := StandardMaterial3D.new()
	ind_l_mat.albedo_color = Color(0.95, 0.58, 0.08)
	ind_l_mat.emission = Color(1.0, 0.62, 0.08)
	var ind_r_mat := ind_l_mat.duplicate() as StandardMaterial3D
	var ind_fz: float = -2.24 if v_type == "DELIVERY" else -2.12
	var ind_rz: float = 1.76 if v_type == "HATCHBACK" else (2.18 if v_type == "DELIVERY" else 2.04)
	var ind_fl := _add_box(visuals_root, "Ind_FL", Vector3(-0.82, 0.58, ind_fz), Vector3(0.14, 0.08, 0.05), ind_l_mat)
	var ind_fr := _add_box(visuals_root, "Ind_FR", Vector3(0.82, 0.58, ind_fz), Vector3(0.14, 0.08, 0.05), ind_r_mat)
	var ind_rl := _add_box(visuals_root, "Ind_RL", Vector3(-0.82, 0.60, ind_rz), Vector3(0.14, 0.08, 0.05), ind_l_mat)
	var ind_rr := _add_box(visuals_root, "Ind_RR", Vector3(0.82, 0.60, ind_rz), Vector3(0.14, 0.08, 0.05), ind_r_mat)

	# Phase 11 Optimization: Merge static sub-meshes by shared material (keeps lights & animated interior parts separate)
	_merge_static_parts(visuals_root, [tail_l, tail_r, rev_l, rev_r, sw_mesh, needle, speedo_dial, rpm_dial, ind_fl, ind_fr, ind_rl, ind_rr])

	return {
		"taillight_l": tail_l,
		"taillight_r": tail_r,
		"reverselight_l": rev_l,
		"reverselight_r": rev_r,
		"steering_wheel": sw_mesh,
		"speed_needle": needle,
		"ind_l_mat": ind_l_mat,
		"ind_r_mat": ind_r_mat
	}

static func _merge_static_parts(root: Node3D, exclude: Array) -> void:
	var groups: Dictionary = {}
	var to_remove: Array[Node] = []
	for child in root.get_children():
		if not (child is MeshInstance3D):
			continue
		if child in exclude or child.name == "SculptedBody":
			continue
		var mi := child as MeshInstance3D
		var mat := mi.material_override
		if mat == null or mi.mesh == null:
			continue
		if not groups.has(mat):
			groups[mat] = []
		(groups[mat] as Array).append(mi)

	var idx := 0
	for mat: Material in groups.keys():
		var list: Array = groups[mat]
		if list.size() <= 1:
			continue
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for mi: MeshInstance3D in list:
			st.append_from(mi.mesh, 0, mi.transform)
			to_remove.append(mi)
		var merged := MeshInstance3D.new()
		merged.name = "MergedGroup_%d" % idx
		idx += 1
		merged.mesh = st.commit()
		merged.material_override = mat
		if mat == mat_interior:
			merged.visibility_range_end = 45.0
		elif mat == mat_chrome:
			merged.visibility_range_end = 65.0
		elif mat == mat_plate or mat == mat_indicator:
			merged.visibility_range_end = 100.0
		elif mat == mat_glass:
			merged.visibility_range_end = 180.0
		else:
			merged.visibility_range_end = 220.0
		root.add_child(merged)

	for n: Node in to_remove:
		n.queue_free()

static func _build_wheel_mesh(wheel_node: Node3D, side_sign: float) -> void:
	var spin_hub := Node3D.new()
	spin_hub.name = "SpinHub"
	wheel_node.add_child(spin_hub)

	# Rubber tire (shared mesh)
	var tire_key := "std_036_024"
	var tire_cyl: CylinderMesh
	if _wheel_tire_cache.has(tire_key):
		tire_cyl = _wheel_tire_cache[tire_key] as CylinderMesh
	else:
		tire_cyl = CylinderMesh.new()
		tire_cyl.top_radius = 0.36
		tire_cyl.bottom_radius = 0.36
		tire_cyl.height = 0.24
		tire_cyl.radial_segments = 16
		_wheel_tire_cache[tire_key] = tire_cyl

	var tire := MeshInstance3D.new()
	tire.name = "Tire"
	tire.mesh = tire_cyl
	tire.material_override = mat_rubber
	tire.rotation.z = PI * 0.5
	tire.visibility_range_end = 200.0
	spin_hub.add_child(tire)

	# Merge AlloyRim + HubCap + 5 Spokes into 1 shared ArrayMesh
	var rim_key := "std_rim_%d" % int(side_sign)
	var rim_mesh: ArrayMesh
	if _wheel_rim_cache.has(rim_key):
		rim_mesh = _wheel_rim_cache[rim_key] as ArrayMesh
	else:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)

		var rim_cyl := CylinderMesh.new()
		rim_cyl.top_radius = 0.22
		rim_cyl.bottom_radius = 0.22
		rim_cyl.height = 0.255
		rim_cyl.radial_segments = 14
		st.append_from(rim_cyl, 0, Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3.ZERO))

		var hub_cyl := CylinderMesh.new()
		hub_cyl.top_radius = 0.06
		hub_cyl.bottom_radius = 0.06
		hub_cyl.height = 0.27
		hub_cyl.radial_segments = 8
		st.append_from(hub_cyl, 0, Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3.ZERO))

		var spoke_box := BoxMesh.new()
		spoke_box.size = Vector3(0.03, 0.36, 0.04)
		for s in range(5):
			var rot := Basis(Vector3.RIGHT, float(s) * (TAU / 5.0))
			st.append_from(spoke_box, 0, Transform3D(rot, Vector3(side_sign * 0.125, 0, 0)))

		rim_mesh = st.commit()
		_wheel_rim_cache[rim_key] = rim_mesh

	var rim_merged := MeshInstance3D.new()
	rim_merged.name = "MergedAlloyRim"
	rim_merged.mesh = rim_mesh
	rim_merged.material_override = mat_rim
	rim_merged.visibility_range_end = 70.0
	spin_hub.add_child(rim_merged)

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

static func _build_custom_wheel(wheel_node: Node3D, radius: float, width: float) -> void:
	var spin_hub := Node3D.new()
	spin_hub.name = "SpinHub"
	wheel_node.add_child(spin_hub)

	var tire_key := "cust_%.2f_%.2f" % [radius, width]
	var tire_cyl: CylinderMesh
	if _wheel_tire_cache.has(tire_key):
		tire_cyl = _wheel_tire_cache[tire_key] as CylinderMesh
	else:
		tire_cyl = CylinderMesh.new()
		tire_cyl.top_radius = radius
		tire_cyl.bottom_radius = radius
		tire_cyl.height = width
		tire_cyl.radial_segments = 16
		_wheel_tire_cache[tire_key] = tire_cyl

	var tire := MeshInstance3D.new()
	tire.name = "Tire"
	tire.mesh = tire_cyl
	tire.material_override = mat_rubber
	tire.rotation.z = PI * 0.5
	tire.visibility_range_end = 190.0
	spin_hub.add_child(tire)

	var rim_key := "cust_rim_%.2f_%.2f" % [radius, width]
	var rim_mesh: ArrayMesh
	if _wheel_rim_cache.has(rim_key):
		rim_mesh = _wheel_rim_cache[rim_key] as ArrayMesh
	else:
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rim_cyl := CylinderMesh.new()
		rim_cyl.top_radius = radius * 0.62
		rim_cyl.bottom_radius = radius * 0.62
		rim_cyl.height = width + 0.015
		rim_cyl.radial_segments = 12
		st.append_from(rim_cyl, 0, Transform3D(Basis(Vector3.FORWARD, PI * 0.5), Vector3.ZERO))

		var spoke_box := BoxMesh.new()
		spoke_box.size = Vector3(width + 0.025, radius * 1.12, 0.03)
		for s in range(5):
			var rot := Basis(Vector3.RIGHT, float(s) * (TAU / 5.0))
			st.append_from(spoke_box, 0, Transform3D(rot, Vector3.ZERO))

		rim_mesh = st.commit()
		_wheel_rim_cache[rim_key] = rim_mesh

	var rim_merged := MeshInstance3D.new()
	rim_merged.name = "MergedRim"
	rim_merged.mesh = rim_mesh
	rim_merged.material_override = mat_rim
	rim_merged.visibility_range_end = 65.0
	spin_hub.add_child(rim_merged)

static func populate_motorcycle(
		visuals_root: Node3D,
		wheel_f: Node3D,
		wheel_r: Node3D,
		paint_mat: StandardMaterial3D,
		head_mat: StandardMaterial3D,
		tail_mat: StandardMaterial3D,
		rev_mat: StandardMaterial3D
	) -> void:
	ensure_shared_materials()
	for c in visuals_root.get_children():
		c.queue_free()
	for w: Node3D in [wheel_f, wheel_r]:
		for c in w.get_children():
			c.queue_free()

	# Two grounded wheels (radius = 0.31m)
	wheel_f.position = Vector3(0, 0.31, -0.68)
	wheel_r.position = Vector3(0, 0.31, 0.68)
	_build_custom_wheel(wheel_f, 0.31, 0.13)
	_build_custom_wheel(wheel_r, 0.31, 0.15)

	# Front & Rear Fenders
	var f_fender := _add_cylinder(visuals_root, "FrontFender", Vector3(0, 0.50, -0.68), 0.34, 0.15, paint_mat)
	f_fender.rotation.z = PI * 0.5
	f_fender.scale = Vector3(0.65, 1.0, 0.85)
	var r_fender := _add_cylinder(visuals_root, "RearFender", Vector3(0, 0.55, 0.72), 0.34, 0.16, mat_bumper)
	r_fender.rotation.z = PI * 0.5
	r_fender.scale = Vector3(0.65, 1.0, 0.85)

	# Tubular Frame & Swingarm
	var down_tube := _add_cylinder(visuals_root, "DownTube", Vector3(0, 0.56, -0.26), 0.035, 0.58, mat_grille)
	down_tube.rotation.x = deg_to_rad(32.0)
	var spine := _add_cylinder(visuals_root, "SpineFrame", Vector3(0, 0.72, 0.05), 0.04, 0.75, mat_grille)
	spine.rotation.x = deg_to_rad(82.0)
	for sx in [-0.11, 0.11]:
		var sw := _add_box(visuals_root, "Swingarm_%d" % int(sx * 100), Vector3(sx, 0.34, 0.42), Vector3(0.04, 0.06, 0.56), mat_rim)
		sw.rotation.x = deg_to_rad(8.0)

	# Engine Block + Cooling Fins + Chrome Exhaust Muffler
	_add_box(visuals_root, "EngineBlock", Vector3(0, 0.44, -0.05), Vector3(0.28, 0.28, 0.34), mat_rim)
	_add_box(visuals_root, "EngineHead", Vector3(0, 0.60, -0.08), Vector3(0.24, 0.12, 0.22), mat_grille)
	var ex_pipe := _add_cylinder(visuals_root, "ExhaustPipe", Vector3(0.16, 0.33, 0.12), 0.032, 0.55, mat_chrome)
	ex_pipe.rotation.x = deg_to_rad(88.0)
	var muffler := _add_cylinder(visuals_root, "ExhaustMuffler", Vector3(0.18, 0.36, 0.55), 0.055, 0.48, mat_chrome)
	muffler.rotation.x = deg_to_rad(82.0)

	# Sculpted Fuel Tank (lofted ArrayMesh)
	var tank_stations := [
		[-0.38, 0.68, 0.78, 0.86, 0.08, 0.14, 0.10],
		[-0.18, 0.68, 0.82, 0.94, 0.12, 0.20, 0.14],
		[0.06,  0.66, 0.78, 0.86, 0.10, 0.16, 0.11]
	]
	var tank_mi := MeshInstance3D.new()
	tank_mi.name = "FuelTank"
	tank_mi.mesh = build_lofted_body_cached("MOTO_TANK", tank_stations)
	tank_mi.material_override = paint_mat
	tank_mi.visibility_range_end = 240.0
	visuals_root.add_child(tank_mi)

	# Contoured Rider & Pillion Seat
	_add_box(visuals_root, "RiderSeat", Vector3(0, 0.76, 0.26), Vector3(0.26, 0.10, 0.36), mat_interior)
	var pil := _add_box(visuals_root, "PillionSeat", Vector3(0, 0.81, 0.56), Vector3(0.24, 0.10, 0.32), mat_interior)
	pil.rotation.x = deg_to_rad(8.0)

	# Angled Front Forks + Handlebars + Grips + Mirrors
	for sx in [-0.11, 0.11]:
		var fork := _add_cylinder(visuals_root, "Fork_%d" % int(sx * 100), Vector3(sx, 0.64, -0.52), 0.028, 0.76, mat_chrome)
		fork.rotation.x = deg_to_rad(-24.0)
	_add_cylinder(visuals_root, "Handlebar", Vector3(0, 0.98, -0.38), 0.02, 0.66, mat_rim).rotation.z = PI * 0.5
	_add_box(visuals_root, "MotoInstrumentCluster", Vector3(0, 1.03, -0.44), Vector3(0.14, 0.07, 0.06), mat_bumper)
	_add_box(visuals_root, "MotoDial", Vector3(0, 1.05, -0.415), Vector3(0.09, 0.04, 0.02), mat_plate)
	for sx in [-0.30, 0.30]:
		_add_cylinder(visuals_root, "Grip_%d" % int(sx * 10), Vector3(sx, 0.98, -0.38), 0.026, 0.12, mat_rubber).rotation.z = PI * 0.5
		_add_cylinder(visuals_root, "MirrorStalk_%d" % int(sx * 10), Vector3(sx * 0.85, 1.05, -0.38), 0.012, 0.14, mat_grille)
		_add_box(visuals_root, "Mirror_%d" % int(sx * 10), Vector3(sx * 0.95, 1.12, -0.38), Vector3(0.11, 0.07, 0.03), mat_grille)

	# Footrests
	for sx in [-0.20, 0.20]:
		_add_box(visuals_root, "Footrest_%d" % int(sx * 10), Vector3(sx, 0.34, 0.08), Vector3(0.14, 0.03, 0.05), mat_rubber)

	# Headlight, Taillight, Indicators, Rear Plate
	_add_cylinder(visuals_root, "HeadlightHousing", Vector3(0, 0.88, -0.54), 0.10, 0.12, mat_grille).rotation.x = PI * 0.5
	var hl := _add_cylinder(visuals_root, "HeadlightLens", Vector3(0, 0.88, -0.60), 0.085, 0.03, head_mat)
	hl.rotation.x = PI * 0.5
	var tl := _add_box(visuals_root, "Taillight", Vector3(0, 0.78, 0.90), Vector3(0.16, 0.07, 0.05), tail_mat)
	var rv := _add_box(visuals_root, "ReverseStub", Vector3(0, 0.72, 0.90), Vector3(0.08, 0.03, 0.03), rev_mat)
	for sx in [-0.14, 0.14]:
		_add_box(visuals_root, "FrontInd_%d" % int(sx * 10), Vector3(sx, 0.84, -0.52), Vector3(0.06, 0.04, 0.05), mat_indicator)
		_add_box(visuals_root, "RearInd_%d" % int(sx * 10), Vector3(sx, 0.76, 0.90), Vector3(0.06, 0.04, 0.05), mat_indicator)
	_add_box(visuals_root, "RearPlate", Vector3(0, 0.62, 0.94), Vector3(0.20, 0.10, 0.02), mat_plate)

	_merge_static_parts(visuals_root, [hl, tl, rv])

static func populate_emergency_vehicle(
		visuals_root: Node3D,
		wheel_nodes: Array[Node3D],
		e_type: String,
		light_red_mat: StandardMaterial3D,
		light_blue_mat: StandardMaterial3D
	) -> Dictionary:
	ensure_shared_materials()
	var tail_mat := mat_emerg_taillight
	var rev_mat := mat_emerg_reverselight
	var lr: MeshInstance3D
	var lb: MeshInstance3D

	if e_type == "POLICE_MOTO":
		var p_mat := _get_cached_paint_mat(Color(0.12, 0.22, 0.46))
		populate_motorcycle(
			visuals_root, wheel_nodes[0], wheel_nodes[2],
			p_mat, mat_headlight, tail_mat, rev_mat
		)
		lr = _add_box(visuals_root, "BeaconRed", Vector3(-0.07, 1.05, 0.72), Vector3(0.08, 0.09, 0.08), light_red_mat)
		lb = _add_box(visuals_root, "BeaconBlue", Vector3(0.07, 1.05, 0.72), Vector3(0.08, 0.09, 0.08), light_blue_mat)
		lr.visibility_range_end = 200.0
		lb.visibility_range_end = 200.0
		return {"light_red": lr, "light_blue": lb}

	var base_col := Color(0.92, 0.93, 0.95)
	var stripe_col := Color(0.10, 0.24, 0.56)
	var v_key := "SEDAN"
	var bar_y := 1.48
	var bar_z := 0.15

	if e_type == "AMBULANCE":
		v_key = "DELIVERY"
		base_col = Color(0.95, 0.95, 0.96)
		stripe_col = Color(0.84, 0.14, 0.16)
		bar_y = 1.98
		bar_z = -0.95
	elif e_type == "FIRE_TRUCK":
		v_key = "DELIVERY"
		base_col = Color(0.82, 0.12, 0.12)
		stripe_col = Color(0.94, 0.92, 0.86)
		bar_y = 1.98
		bar_z = -0.95

	var paint_mat := _get_cached_paint_mat(base_col)
	var stripe_mat := _get_cached_paint_mat(stripe_col)
	populate_detailed_vehicle(visuals_root, wheel_nodes, v_key, paint_mat, tail_mat, rev_mat)

	# Merge both side stripes into 1 mesh instead of 2 separate draw calls
	var st_stripe := SurfaceTool.new()
	st_stripe.begin(Mesh.PRIMITIVE_TRIANGLES)
	var stripe_box := BoxMesh.new()
	stripe_box.size = Vector3(0.03, 0.14, 3.2)
	st_stripe.append_from(stripe_box, 0, Transform3D(Basis.IDENTITY, Vector3(-0.97, 0.62, 0.0)))
	st_stripe.append_from(stripe_box, 0, Transform3D(Basis.IDENTITY, Vector3(0.97, 0.62, 0.0)))
	var merged_stripes := MeshInstance3D.new()
	merged_stripes.name = "MergedSideStripes"
	merged_stripes.mesh = st_stripe.commit()
	merged_stripes.material_override = stripe_mat
	merged_stripes.visibility_range_end = 220.0
	visuals_root.add_child(merged_stripes)

	var bar_base := _add_box(visuals_root, "LightBarBase", Vector3(0, bar_y, bar_z), Vector3(1.12, 0.07, 0.24), mat_grille)
	bar_base.visibility_range_end = 200.0
	lr = _add_box(visuals_root, "LightBarRed", Vector3(-0.34, bar_y + 0.06, bar_z), Vector3(0.42, 0.09, 0.20), light_red_mat)
	lb = _add_box(visuals_root, "LightBarBlue", Vector3(0.34, bar_y + 0.06, bar_z), Vector3(0.42, 0.09, 0.20), light_blue_mat)
	lr.visibility_range_end = 220.0
	lb.visibility_range_end = 220.0
	return {"light_red": lr, "light_blue": lb}

static func populate_erickshaw(
		visuals_root: Node3D,
		wheel_f: Node3D,
		wheel_rl: Node3D,
		wheel_rr: Node3D,
		paint_mat: StandardMaterial3D,
		canopy_mat: StandardMaterial3D,
		mithila_mat: StandardMaterial3D,
		head_mat: StandardMaterial3D,
		tail_mat: StandardMaterial3D,
		rev_mat: StandardMaterial3D
	) -> void:
	ensure_shared_materials()
	for c in visuals_root.get_children():
		c.queue_free()
	for w: Node3D in [wheel_f, wheel_rl, wheel_rr]:
		for c in w.get_children():
			c.queue_free()

	# Three grounded wheels (radius = 0.24m)
	wheel_f.position = Vector3(0, 0.24, -1.05)
	wheel_rl.position = Vector3(-0.62, 0.24, 0.85)
	wheel_rr.position = Vector3(0.62, 0.24, 0.85)
	_build_custom_wheel(wheel_f, 0.24, 0.14)
	_build_custom_wheel(wheel_rl, 0.24, 0.15)
	_build_custom_wheel(wheel_rr, 0.24, 0.15)

	# Front cowling (sculpted lofted nose)
	var cowl_stations := [
		[-1.22, 0.30, 0.68, 0.88, 0.22, 0.30, 0.24],
		[-0.95, 0.28, 0.82, 1.02, 0.34, 0.44, 0.36],
		[-0.65, 0.28, 0.86, 1.06, 0.42, 0.50, 0.40]
	]
	var cowl_mi := MeshInstance3D.new()
	cowl_mi.name = "FrontCowling"
	cowl_mi.mesh = build_lofted_body_cached("ERICK_COWL", cowl_stations)
	cowl_mi.material_override = paint_mat
	cowl_mi.visibility_range_end = 240.0
	visuals_root.add_child(cowl_mi)

	# Front fork & mudguard
	_add_cylinder(visuals_root, "FrontFork", Vector3(0, 0.54, -1.00), 0.04, 0.60, mat_grille).rotation.x = deg_to_rad(-16.0)
	_add_box(visuals_root, "FrontMudguard", Vector3(0, 0.48, -1.05), Vector3(0.20, 0.06, 0.46), paint_mat)
	_add_cylinder(visuals_root, "Handlebar", Vector3(0, 1.08, -0.78), 0.02, 0.58, mat_rim).rotation.z = PI * 0.5
	_add_box(visuals_root, "ErickDashboard", Vector3(0, 0.95, -0.84), Vector3(0.32, 0.12, 0.10), mat_bumper)
	_add_box(visuals_root, "ErickGauge", Vector3(0, 0.98, -0.79), Vector3(0.14, 0.06, 0.02), mat_plate)

	# Tinted Windshield
	var ws := _add_box(visuals_root, "Windshield", Vector3(0, 1.36, -0.82), Vector3(0.84, 0.58, 0.04), mat_glass)
	ws.rotation.x = deg_to_rad(18.0)

	# Chassis Floorboard + Rear Passenger Compartment + Driver & Passenger Seats
	_add_box(visuals_root, "FloorPlatform", Vector3(0, 0.30, 0.15), Vector3(1.16, 0.10, 1.95), mat_bumper)
	_add_box(visuals_root, "DriverSeat", Vector3(0, 0.64, -0.35), Vector3(0.46, 0.32, 0.38), mat_interior)
	_add_box(visuals_root, "DriverBackrest", Vector3(0, 0.88, -0.18), Vector3(0.44, 0.34, 0.08), mat_interior)

	# Rear passenger compartment walls (open rear entrance) + facing benches
	for sx in [-0.56, 0.56]:
		_add_box(visuals_root, "SideBody_%d" % int(sx * 10), Vector3(sx, 0.62, 0.62), Vector3(0.08, 0.56, 1.15), paint_mat)
	_add_box(visuals_root, "PassengerBench_F", Vector3(0, 0.58, 0.25), Vector3(0.98, 0.26, 0.36), mat_interior)
	_add_box(visuals_root, "PassengerBench_R", Vector3(0, 0.58, 0.92), Vector3(0.98, 0.26, 0.36), mat_interior)
	_add_box(visuals_root, "RearStep", Vector3(0, 0.24, 1.18), Vector3(0.90, 0.06, 0.18), mat_rim)

	# Canopy Roof + 4 Corner Supports + Mithila Decorative Trim
	for px in [-0.52, 0.52]:
		_add_cylinder(visuals_root, "FrontPillar_%d" % int(px * 10), Vector3(px, 1.32, -0.68), 0.025, 0.88, mat_rim)
		_add_cylinder(visuals_root, "RearPillar_%d" % int(px * 10), Vector3(px, 1.32, 1.12), 0.025, 0.88, mat_rim)
	_add_box(visuals_root, "RoofCanopy", Vector3(0, 1.78, 0.22), Vector3(1.18, 0.10, 2.05), canopy_mat)
	_add_box(visuals_root, "RoofCrown", Vector3(0, 1.86, 0.22), Vector3(0.96, 0.08, 1.82), canopy_mat)
	_add_box(visuals_root, "MithilaTrim_L", Vector3(-0.60, 1.74, 0.22), Vector3(0.03, 0.12, 2.02), mithila_mat)
	_add_box(visuals_root, "MithilaTrim_R", Vector3(0.60, 1.74, 0.22), Vector3(0.03, 0.12, 2.02), mithila_mat)

	# Headlight, Indicators, Brake/Reverse Lights, Number Plates
	var hl := _add_cylinder(visuals_root, "Headlight", Vector3(0, 0.72, -1.23), 0.09, 0.04, head_mat)
	hl.rotation.x = PI * 0.5
	for sx in [-0.26, 0.26]:
		_add_box(visuals_root, "FrontInd_%d" % int(sx * 10), Vector3(sx, 0.72, -1.20), Vector3(0.08, 0.06, 0.05), mat_indicator)
	var tl := _add_box(visuals_root, "Taillight_L", Vector3(-0.46, 0.56, 1.20), Vector3(0.16, 0.08, 0.04), tail_mat)
	var tr := _add_box(visuals_root, "Taillight_R", Vector3(0.46, 0.56, 1.20), Vector3(0.16, 0.08, 0.04), tail_mat)
	var rv := _add_box(visuals_root, "ReverseLight", Vector3(0.0, 0.48, 1.20), Vector3(0.14, 0.06, 0.04), rev_mat)
	_add_box(visuals_root, "Plate_F", Vector3(0, 0.48, -1.23), Vector3(0.26, 0.09, 0.02), mat_plate)
	_add_box(visuals_root, "Plate_R", Vector3(0, 0.40, 1.20), Vector3(0.26, 0.09, 0.02), mat_plate)

	_merge_static_parts(visuals_root, [hl, tl, tr, rv])

static func populate_public_transport(
		visuals_root: Node3D,
		wheels: Array[Node3D],
		bus_type: String,
		paint_mat: Material,
		stripe_mat: Material,
		head_mat: Material,
		tail_mat: Material,
		rev_mat: Material
	) -> void:
	ensure_shared_materials()
	var is_bus := (bus_type == "CITY_BUS")
	var len_z: float = 7.4 if is_bus else 5.0
	var wid_x: float = 2.30 if is_bus else 1.98
	var body_h: float = 2.25 if is_bus else 1.85
	var wheel_r: float = 0.42 if is_bus else 0.36
	var wheel_w: float = 0.24 if is_bus else 0.20
	var wb_z: float = 2.25 if is_bus else 1.50
	var track_x: float = (wid_x * 0.5) - 0.10

	var wheel_pos := [
		Vector3(-track_x, wheel_r, -wb_z),
		Vector3(track_x, wheel_r, -wb_z),
		Vector3(-track_x, wheel_r, wb_z),
		Vector3(track_x, wheel_r, wb_z)
	]
	for i in 4:
		if i < wheels.size() and wheels[i]:
			wheels[i].position = wheel_pos[i]
			_build_custom_wheel(wheels[i], wheel_r, wheel_w)

	var body_y: float = wheel_r * 0.85 + body_h * 0.5
	_add_box(visuals_root, "BusChassis", Vector3(0, wheel_r * 0.72, 0), Vector3(wid_x * 0.94, 0.24, len_z * 0.98), mat_bumper)
	_add_box(visuals_root, "BusBody", Vector3(0, body_y, 0), Vector3(wid_x, body_h, len_z), paint_mat)
	_add_box(visuals_root, "BusStripe", Vector3(0, body_y - 0.22, 0), Vector3(wid_x + 0.03, 0.34, len_z + 0.02), stripe_mat)

	# Front windshield & rear glass
	_add_box(visuals_root, "Windshield", Vector3(0, body_y + 0.35, -len_z * 0.5 - 0.02), Vector3(wid_x * 0.86, 0.85, 0.05), mat_glass)
	_add_box(visuals_root, "RearGlass", Vector3(0, body_y + 0.35, len_z * 0.5 + 0.02), Vector3(wid_x * 0.74, 0.65, 0.05), mat_glass)

	# Side passenger windows & doors
	var win_count: int = 4 if is_bus else 3
	var win_span: float = (len_z - 1.5) / float(win_count)
	for wi in win_count:
		var wz: float = -len_z * 0.5 + 1.0 + (float(wi) + 0.5) * win_span
		for sx in [-wid_x * 0.5 - 0.02, wid_x * 0.5 + 0.02]:
			_add_box(visuals_root, "SideWin_%d_%d" % [wi, int(sx * 10)], Vector3(sx, body_y + 0.35, wz), Vector3(0.04, 0.68, win_span * 0.72), mat_glass)

	_add_box(visuals_root, "DoorPanel_F", Vector3(wid_x * 0.5 + 0.02, body_y - 0.15, -len_z * 0.32), Vector3(0.05, body_h * 0.78, 0.92), mat_interior)
	if is_bus:
		_add_box(visuals_root, "DoorPanel_R", Vector3(wid_x * 0.5 + 0.02, body_y - 0.15, len_z * 0.25), Vector3(0.05, body_h * 0.78, 0.92), mat_interior)

	# Roof rack & vent units
	var roof_y: float = body_y + body_h * 0.5
	_add_box(visuals_root, "RoofRack", Vector3(0, roof_y + 0.08, 0.2), Vector3(wid_x * 0.76, 0.12, len_z * 0.65), mat_rim)
	_add_box(visuals_root, "RoofVent", Vector3(0, roof_y + 0.10, -len_z * 0.22), Vector3(0.85, 0.14, 0.85), mat_bumper)

	# Public Transport Interior: Driver Area, Passenger Seating, Handrails & Interior Light Strip
	_add_box(visuals_root, "BusDriverDash", Vector3(-wid_x * 0.22, body_y - 0.10, -len_z * 0.42), Vector3(0.85, 0.52, 0.42), mat_interior)
	_add_box(visuals_root, "BusDriverSeat", Vector3(-wid_x * 0.25, body_y - 0.18, -len_z * 0.30), Vector3(0.52, 0.72, 0.48), mat_interior)
	var seat_rows: int = 4 if is_bus else 2
	for sr in seat_rows:
		var sz: float = -len_z * 0.10 + float(sr) * 1.15
		_add_box(visuals_root, "BusSeat_L_%d" % sr, Vector3(-wid_x * 0.28, body_y - 0.28, sz), Vector3(0.68, 0.55, 0.46), mat_interior)
		_add_box(visuals_root, "BusSeat_R_%d" % sr, Vector3(wid_x * 0.28, body_y - 0.28, sz), Vector3(0.68, 0.55, 0.46), mat_interior)
	for hx in [-wid_x * 0.22, wid_x * 0.22]:
		_add_box(visuals_root, "BusHandrail_%d" % int(hx * 10), Vector3(hx, body_y + 0.72, 0.2), Vector3(0.04, 0.04, len_z * 0.68), mat_chrome)
	var int_light_mat := StandardMaterial3D.new()
	int_light_mat.albedo_color = Color(1.0, 0.94, 0.78)
	int_light_mat.emission_enabled = true
	int_light_mat.emission = Color(1.0, 0.92, 0.72)
	int_light_mat.emission_energy_multiplier = 0.75
	_add_box(visuals_root, "BusInteriorLightStrip", Vector3(0, roof_y - 0.16, 0.0), Vector3(0.18, 0.04, len_z * 0.70), int_light_mat)

	# Bumpers, Grille, Plates, Headlights & Taillights
	_add_box(visuals_root, "Bumper_F", Vector3(0, wheel_r * 0.75, -len_z * 0.5 - 0.06), Vector3(wid_x * 0.98, 0.24, 0.14), mat_bumper)
	_add_box(visuals_root, "Bumper_R", Vector3(0, wheel_r * 0.75, len_z * 0.5 + 0.06), Vector3(wid_x * 0.98, 0.24, 0.14), mat_bumper)
	_add_box(visuals_root, "Grille_F", Vector3(0, wheel_r * 0.75 + 0.34, -len_z * 0.5 - 0.02), Vector3(wid_x * 0.56, 0.28, 0.04), mat_grille)
	_add_box(visuals_root, "Plate_F", Vector3(0, wheel_r * 0.75, -len_z * 0.5 - 0.14), Vector3(0.42, 0.11, 0.02), mat_plate)
	_add_box(visuals_root, "Plate_R", Vector3(0, wheel_r * 0.75, len_z * 0.5 + 0.14), Vector3(0.42, 0.11, 0.02), mat_plate)

	var hl_l := _add_box(visuals_root, "Headlight_L", Vector3(-wid_x * 0.36, wheel_r * 0.75 + 0.32, -len_z * 0.5 - 0.03), Vector3(0.26, 0.14, 0.05), head_mat)
	var hl_r := _add_box(visuals_root, "Headlight_R", Vector3(wid_x * 0.36, wheel_r * 0.75 + 0.32, -len_z * 0.5 - 0.03), Vector3(0.26, 0.14, 0.05), head_mat)
	var tl_l := _add_box(visuals_root, "Taillight_L", Vector3(-wid_x * 0.38, wheel_r * 0.75 + 0.35, len_z * 0.5 + 0.03), Vector3(0.24, 0.16, 0.05), tail_mat)
	var tl_r := _add_box(visuals_root, "Taillight_R", Vector3(wid_x * 0.38, wheel_r * 0.75 + 0.35, len_z * 0.5 + 0.03), Vector3(0.24, 0.16, 0.05), tail_mat)
	var rv := _add_box(visuals_root, "ReverseLight", Vector3(0.0, wheel_r * 0.75 + 0.32, len_z * 0.5 + 0.03), Vector3(0.22, 0.10, 0.05), rev_mat)

	_merge_static_parts(visuals_root, [hl_l, hl_r, tl_l, tl_r, rv])
