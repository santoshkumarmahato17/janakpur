extends RefCounted
## Shared lightweight materials and procedural ImageTextures for Janakpur City (Phase 10).
## Zero external image files; all textures are compact 64x64 / 128x128 procedural patterns.

static var _ready_done: bool = false

static var mat_terrain: StandardMaterial3D
static var mat_asphalt: StandardMaterial3D
static var mat_narrow_road: StandardMaterial3D
static var mat_sidewalk: StandardMaterial3D
static var mat_curb: StandardMaterial3D
static var mat_plaza: StandardMaterial3D
static var mat_lane_white: StandardMaterial3D
static var mat_drain: StandardMaterial3D
static var mat_water: StandardMaterial3D
static var mat_ghat: StandardMaterial3D
static var mat_railing: StandardMaterial3D
static var mat_janaki_white: StandardMaterial3D
static var mat_janaki_cream: StandardMaterial3D
static var mat_gold: StandardMaterial3D
static var mat_mithila_band: StandardMaterial3D
static var mat_brick_red: StandardMaterial3D
static var mat_pagoda_roof: StandardMaterial3D
static var mat_wood: StandardMaterial3D
static var mat_marigold: StandardMaterial3D
static var mat_crimson: StandardMaterial3D
static var mat_glass: StandardMaterial3D
static var mat_shutter: StandardMaterial3D
static var mat_roof_concrete: StandardMaterial3D
static var mat_tank_black: StandardMaterial3D
static var mat_tank_blue: StandardMaterial3D
static var mat_pole: StandardMaterial3D
static var mat_lamp_bulb: StandardMaterial3D
static var mat_wire: StandardMaterial3D
static var mat_tree_trunk: StandardMaterial3D
static var mat_tree_leaf: StandardMaterial3D

static var shop_wall_mats: Array[StandardMaterial3D] = []
static var shop_awning_mats: Array[StandardMaterial3D] = []
static var shop_sign_mats: Array[StandardMaterial3D] = []
static var res_wall_mats: Array[StandardMaterial3D] = []

static func ensure_initialized() -> void:
	if _ready_done:
		return
	_ready_done = true

	var terrain_tex := _make_noise_tex(64, Color(0.45, 0.44, 0.36), 0.045)
	mat_terrain = _make_tex_mat(terrain_tex, 0.96, Vector3(0.06, 0.06, 0.06))

	var asphalt_tex := _make_noise_tex(64, Color(0.16, 0.16, 0.18), 0.035)
	mat_asphalt = _make_tex_mat(asphalt_tex, 0.92, Vector3(0.08, 0.08, 0.08))
	var narrow_tex := _make_noise_tex(64, Color(0.24, 0.23, 0.21), 0.03)
	mat_narrow_road = _make_tex_mat(narrow_tex, 0.94, Vector3(0.10, 0.10, 0.10))

	var stone_tex := _make_grid_tex(64, Color(0.66, 0.62, 0.56), Color(0.54, 0.50, 0.45))
	mat_sidewalk = _make_tex_mat(stone_tex, 0.88, Vector3(0.25, 0.25, 0.25))
	mat_plaza = _make_tex_mat(stone_tex, 0.84, Vector3(0.2, 0.2, 0.2))
	mat_ghat = _make_tex_mat(stone_tex, 0.86, Vector3(0.3, 0.3, 0.3))

	mat_curb = _make_mat(Color(0.46, 0.44, 0.41), 0.9)
	mat_lane_white = _make_mat(Color(0.92, 0.91, 0.88), 0.7)
	mat_drain = _make_mat(Color(0.15, 0.16, 0.17), 0.75)

	mat_water = StandardMaterial3D.new()
	mat_water.albedo_color = Color(0.09, 0.36, 0.52)
	mat_water.roughness = 0.07
	mat_water.metallic = 0.38
	mat_water.normal_enabled = true
	mat_water.normal_scale = 0.32
	mat_water.normal_texture = _make_water_normal_tex(64)
	mat_water.uv1_scale = Vector3(0.08, 0.08, 0.08)

	mat_railing = _make_mat(Color(0.24, 0.26, 0.28), 0.42)
	mat_railing.metallic = 0.72
	mat_janaki_white = _make_tex_mat(_make_noise_tex(64, Color(0.88, 0.86, 0.82), 0.015), 0.62, Vector3(0.15, 0.15, 0.15))
	mat_janaki_cream = _make_tex_mat(_make_noise_tex(64, Color(0.84, 0.79, 0.70), 0.02), 0.66, Vector3(0.15, 0.15, 0.15))
	mat_gold = StandardMaterial3D.new()
	mat_gold.albedo_color = Color(0.90, 0.70, 0.22)
	mat_gold.metallic = 0.82
	mat_gold.roughness = 0.22

	var mithila_tex := _make_mithila_tex(64)
	mat_mithila_band = _make_tex_mat(mithila_tex, 0.78, Vector3(0.5, 0.5, 0.5))

	mat_brick_red = _make_tex_mat(_make_noise_tex(64, Color(0.64, 0.26, 0.20), 0.03), 0.84, Vector3(0.2, 0.2, 0.2))
	mat_pagoda_roof = _make_mat(Color(0.28, 0.19, 0.14), 0.72)
	mat_wood = _make_mat(Color(0.36, 0.23, 0.14), 0.82)
	mat_marigold = _make_mat(Color(0.96, 0.62, 0.08), 0.75)
	mat_crimson = _make_mat(Color(0.78, 0.12, 0.16), 0.75)

	mat_glass = StandardMaterial3D.new()
	mat_glass.albedo_color = Color(0.10, 0.18, 0.24)
	mat_glass.roughness = 0.08
	mat_glass.metallic = 0.55
	mat_glass.emission = Color(0.95, 0.72, 0.38)
	mat_glass.emission_energy_multiplier = 0.45
	mat_glass.emission_enabled = false

	mat_shutter = _make_mat(Color(0.34, 0.37, 0.40), 0.65)
	mat_roof_concrete = _make_mat(Color(0.54, 0.52, 0.49), 0.92)
	mat_tank_black = _make_mat(Color(0.12, 0.12, 0.13), 0.55)
	mat_tank_blue = _make_mat(Color(0.14, 0.38, 0.68), 0.45)
	mat_pole = _make_mat(Color(0.36, 0.37, 0.39), 0.78)
	mat_lamp_bulb = StandardMaterial3D.new()
	mat_lamp_bulb.albedo_color = Color(0.88, 0.85, 0.76)
	mat_lamp_bulb.emission = Color(1.0, 0.78, 0.38)
	mat_lamp_bulb.emission_energy_multiplier = 2.2
	mat_lamp_bulb.emission_enabled = false
	mat_wire = _make_mat(Color(0.08, 0.08, 0.09), 0.9)
	mat_tree_trunk = _make_mat(Color(0.35, 0.24, 0.16), 0.95)
	mat_tree_leaf = _make_mat(Color(0.18, 0.43, 0.19), 0.88)

	# 6 distinct shop palettes: Grocery, Clothing, Tea, Restaurant, Electronics, General
	var s_walls := [
		Color(0.86, 0.77, 0.56), Color(0.72, 0.80, 0.86), Color(0.88, 0.84, 0.75),
		Color(0.84, 0.64, 0.54), Color(0.76, 0.79, 0.82), Color(0.82, 0.84, 0.72)
	]
	var s_awnings := [
		Color(0.18, 0.52, 0.28), Color(0.68, 0.20, 0.28), Color(0.82, 0.46, 0.14),
		Color(0.74, 0.18, 0.18), Color(0.16, 0.38, 0.68), Color(0.28, 0.44, 0.58)
	]
	var s_signs := [
		Color(0.14, 0.46, 0.24), Color(0.58, 0.16, 0.32), Color(0.76, 0.38, 0.10),
		Color(0.68, 0.14, 0.14), Color(0.12, 0.32, 0.62), Color(0.22, 0.36, 0.50)
	]
	for i in range(6):
		shop_wall_mats.append(_make_tex_mat(_make_noise_tex(64, s_walls[i], 0.02), 0.86, Vector3(0.15, 0.15, 0.15)))
		shop_awning_mats.append(_make_mat(s_awnings[i], 0.82))
		shop_sign_mats.append(_make_mat(s_signs[i], 0.55))

	# 4 residential concrete palettes
	for c: Color in [
		Color(0.84, 0.76, 0.68),
		Color(0.70, 0.78, 0.84),
		Color(0.88, 0.85, 0.78),
		Color(0.76, 0.80, 0.72)
	]:
		res_wall_mats.append(_make_tex_mat(_make_noise_tex(64, c, 0.02), 0.88, Vector3(0.15, 0.15, 0.15)))

static func _make_mat(col: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	return m

static func _make_tex_mat(tex: Texture2D, rough: float, uv_scale: Vector3) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.roughness = rough
	m.uv1_scale = uv_scale
	m.uv1_triplanar = true
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	return m

static func _make_noise_tex(sz: int, base: Color, variance: float) -> ImageTexture:
	var img := Image.create(sz, sz, false, Image.FORMAT_RGB8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for y in sz:
		for x in sz:
			var d := rng.randf_range(-variance, variance)
			img.set_pixel(x, y, Color(clampf(base.r + d, 0.0, 1.0), clampf(base.g + d, 0.0, 1.0), clampf(base.b + d, 0.0, 1.0)))
	return ImageTexture.create_from_image(img)

static func _make_grid_tex(sz: int, fill: Color, line: Color) -> ImageTexture:
	var img := Image.create(sz, sz, false, Image.FORMAT_RGB8)
	for y in sz:
		for x in sz:
			var is_line := (x % 16 == 0) or (y % 16 == 0)
			img.set_pixel(x, y, line if is_line else fill)
	return ImageTexture.create_from_image(img)

static func _make_mithila_tex(sz: int) -> ImageTexture:
	var img := Image.create(sz, sz, false, Image.FORMAT_RGB8)
	var cream := Color(0.95, 0.91, 0.82)
	var red := Color(0.76, 0.16, 0.18)
	var saffron := Color(0.92, 0.60, 0.12)
	var indigo := Color(0.16, 0.24, 0.48)
	for y in sz:
		for x in sz:
			var col := cream
			if y < 6 or y >= sz - 6:
				col = red
			elif y < 12 or y >= sz - 12:
				col = saffron
			else:
				var dx := absi((x % 32) - 16)
				var dy := absi(y - 32)
				if dx + dy < 10:
					col = red
				elif dx + dy < 14:
					col = indigo
			img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)

static func _make_water_normal_tex(sz: int) -> ImageTexture:
	var img := Image.create(sz, sz, false, Image.FORMAT_RGB8)
	for y in sz:
		for x in sz:
			var u := float(x) / float(sz) * TAU
			var v := float(y) / float(sz) * TAU
			var nx := cos(u * 3.0 + sin(v * 2.0)) * 0.25 + 0.5
			var ny := sin(v * 4.0 + cos(u * 2.0)) * 0.25 + 0.5
			img.set_pixel(x, y, Color(nx, ny, 0.92))
	return ImageTexture.create_from_image(img)
