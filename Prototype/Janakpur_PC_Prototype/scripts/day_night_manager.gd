extends Node3D
## Modular Day/Night Cycle Manager for Janakpur Open World (Phase 12).
## 24-hour cycle (default 20 real-world minutes = 1200s) with 7 smooth stages:
## Sunrise, Morning, Noon, Afternoon, Sunset, Evening, Night.
## Coordinates with WeatherManager and controls automatic nighttime city lighting.

const JMats := preload("res://scripts/janakpur_materials.gd")

@export var day_duration_seconds: float = 1200.0 # 20 minutes per full day
@export var time_of_day_hours: float = 10.5      # Start at pleasant Morning (10:30)
@export var time_speed_multiplier: float = 1.0
@export var auto_advance: bool = true

var _sun: DirectionalLight3D = null
var _world_env: WorldEnvironment = null
var _sky_mat: ProceduralSkyMaterial = null
var _env: Environment = null
var _weather_mgr: Node3D = null
var _night_hub_lights: Array[OmniLight3D] = []
var _night_lights_on: bool = false
var _light_update_timer: float = 0.0
var _last_cloudiness: float = -1.0
var _cloud_mesh: MeshInstance3D = null
var _cloud_mat: StandardMaterial3D = null
var _cloud_mesh_upper: MeshInstance3D = null
var _cloud_mat_upper: StandardMaterial3D = null
var _cloud_mesh_cirrus: MeshInstance3D = null
var _cloud_mat_cirrus: StandardMaterial3D = null
var _moon_mesh: MeshInstance3D = null
var _moon_mat: StandardMaterial3D = null
var _stars_mm: MultiMeshInstance3D = null
var _stars_mat: StandardMaterial3D = null

func _ready() -> void:
	JMats.ensure_initialized()
	_sun = get_node_or_null("../Environment/SunLight")
	_world_env = get_node_or_null("../Environment/WorldEnvironment")
	_weather_mgr = get_node_or_null("../WeatherManager")
	if _world_env and _world_env.environment:
		_env = _world_env.environment
		if _env.sky and _env.sky.sky_material is ProceduralSkyMaterial:
			_sky_mat = _env.sky.sky_material as ProceduralSkyMaterial
			_sky_mat.sky_curve = 0.28
			_sky_mat.ground_curve = 0.10
			_sky_mat.sun_angle_max = 18.0
			_sky_mat.sun_curve = 0.14
		_env.fog_enabled = true
		_env.fog_density = 0.0012
		_env.fog_sky_affect = 0.14
		_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
		_env.ambient_light_sky_contribution = 0.65
	_create_cloud_layer()
	_create_moon_and_stars()
	_create_night_hub_lights()
	_apply_lighting()

func _create_cloud_layer() -> void:
	var sz := 128
	var img := Image.create(sz, sz, false, Image.FORMAT_RGBA8)
	for y in sz:
		for x in sz:
			var u := float(x) / float(sz) * TAU
			var v := float(y) / float(sz) * TAU
			var f1 := sin(u * 2.0 + cos(v)) + cos(v * 2.0 - sin(u))
			var f2 := sin((u + v) * 3.0) * 0.5 + cos((u - v * 2.0) * 5.0) * 0.25
			var f3 := sin(u * 7.0 + v * 4.0) * 0.12
			var n := (f1 + f2 + f3) * 0.22 + 0.5
			var alpha := clampf((n - 0.44) * 1.85, 0.0, 0.78)
			img.set_pixel(x, y, Color(1.0, 1.0, 1.0, alpha))
	var c_tex := ImageTexture.create_from_image(img)

	_cloud_mat = StandardMaterial3D.new()
	_cloud_mat.albedo_texture = c_tex
	_cloud_mat.albedo_color = Color(1.0, 0.99, 0.97, 0.42)
	_cloud_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_cloud_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_cloud_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_cloud_mat.uv1_scale = Vector3(7.0, 7.0, 1.0)

	var plane := PlaneMesh.new()
	plane.size = Vector2(1400.0, 1400.0)
	_cloud_mesh = MeshInstance3D.new()
	_cloud_mesh.name = "CloudLayer"
	_cloud_mesh.mesh = plane
	_cloud_mesh.material_override = _cloud_mat
	_cloud_mesh.position = Vector3(40.0, 135.0, 0.0)
	_cloud_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cloud_mesh.visibility_range_end = 900.0
	add_child(_cloud_mesh)

	# Second higher-altitude parallax cloud layer for sky depth (only 2 triangles)
	_cloud_mat_upper = _cloud_mat.duplicate() as StandardMaterial3D
	_cloud_mat_upper.uv1_scale = Vector3(4.5, 4.5, 1.0)
	_cloud_mat_upper.uv1_offset = Vector3(0.35, 0.22, 0.0)
	_cloud_mesh_upper = MeshInstance3D.new()
	_cloud_mesh_upper.name = "CloudLayer_Upper"
	_cloud_mesh_upper.mesh = plane
	_cloud_mesh_upper.material_override = _cloud_mat_upper
	_cloud_mesh_upper.position = Vector3(40.0, 185.0, 0.0)
	_cloud_mesh_upper.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cloud_mesh_upper.visibility_range_end = 950.0
	add_child(_cloud_mesh_upper)

	# Third high-altitude cirrus layer (visible on High preset)
	_cloud_mat_cirrus = _cloud_mat.duplicate() as StandardMaterial3D
	_cloud_mat_cirrus.uv1_scale = Vector3(2.8, 2.8, 1.0)
	_cloud_mat_cirrus.uv1_offset = Vector3(0.68, 0.51, 0.0)
	_cloud_mesh_cirrus = MeshInstance3D.new()
	_cloud_mesh_cirrus.name = "CloudLayer_Cirrus"
	_cloud_mesh_cirrus.mesh = plane
	_cloud_mesh_cirrus.material_override = _cloud_mat_cirrus
	_cloud_mesh_cirrus.position = Vector3(40.0, 240.0, 0.0)
	_cloud_mesh_cirrus.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_cloud_mesh_cirrus.visibility_range_end = 1000.0
	add_child(_cloud_mesh_cirrus)

func _create_moon_and_stars() -> void:
	_moon_mat = StandardMaterial3D.new()
	_moon_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_moon_mat.albedo_color = Color(0.96, 0.95, 0.88, 0.0)
	_moon_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA

	var ms := SphereMesh.new()
	ms.radius = 14.0
	ms.height = 28.0
	_moon_mesh = MeshInstance3D.new()
	_moon_mesh.name = "NightMoon"
	_moon_mesh.mesh = ms
	_moon_mesh.material_override = _moon_mat
	_moon_mesh.position = Vector3(-180.0, 290.0, -320.0)
	_moon_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_moon_mesh)

	_stars_mat = StandardMaterial3D.new()
	_stars_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_stars_mat.albedo_color = Color(0.95, 0.97, 1.0, 0.0)
	_stars_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_stars_mat.cull_mode = BaseMaterial3D.CULL_DISABLED

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = 90
	var qm := BoxMesh.new()
	qm.size = Vector3(1.6, 1.6, 1.6)
	mm.mesh = qm
	var rng := RandomNumberGenerator.new()
	rng.seed = 202701
	for i in 90:
		var theta := rng.randf_range(0.0, TAU)
		var phi := rng.randf_range(0.28, 1.35)
		var r := 620.0
		var pos := Vector3(cos(theta) * cos(phi) * r, sin(phi) * r, sin(theta) * cos(phi) * r)
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, pos))

	_stars_mm = MultiMeshInstance3D.new()
	_stars_mm.name = "NightStars"
	_stars_mm.multimesh = mm
	_stars_mm.material_override = _stars_mat
	_stars_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_stars_mm.visible = false
	add_child(_stars_mm)

func _create_night_hub_lights() -> void:
	# 3 lightweight, shadowless OmniLight3Ds for key Janakpur hubs at night
	var hubs := [
		Vector3(0, 6.5, 0),       # Janak Chowk
		Vector3(-179, 10.0, -70), # Janaki Mandir South Facade & Plaza
		Vector3(99, 7.0, 72)      # Ram Mandir
	]
	for i in hubs.size():
		var l := OmniLight3D.new()
		l.name = "NightHubLight_%d" % i
		l.position = hubs[i]
		l.light_color = Color(1.0, 0.80, 0.45)
		l.light_energy = 0.0
		l.omni_range = 42.0
		l.shadow_enabled = false
		l.visible = false
		add_child(l)
		_night_hub_lights.append(l)

func _process(delta: float) -> void:
	if auto_advance and day_duration_seconds > 0.0:
		var hours_per_sec := (24.0 / day_duration_seconds) * time_speed_multiplier
		time_of_day_hours = fmod(time_of_day_hours + hours_per_sec * delta, 24.0)
	_light_update_timer += delta
	var cur_cloud: float = _weather_mgr.cloudiness if _weather_mgr else 0.0
	if _light_update_timer >= 0.25 or not is_equal_approx(cur_cloud, _last_cloudiness):
		_light_update_timer = 0.0
		_last_cloudiness = cur_cloud
		_apply_lighting()

func set_time_hours(hours: float) -> void:
	time_of_day_hours = fmod(maxf(0.0, hours), 24.0)
	_apply_lighting()

func get_time_string() -> String:
	var total_mins := int(time_of_day_hours * 60.0)
	var hh := (total_mins / 60) % 24
	var mm := total_mins % 60
	return "%02d:%02d" % [hh, mm]

func get_stage_name() -> String:
	var h := time_of_day_hours
	if h >= 5.5 and h < 7.0:
		return "SUNRISE"
	elif h >= 7.0 and h < 10.5:
		return "MORNING"
	elif h >= 10.5 and h < 14.5:
		return "NOON"
	elif h >= 14.5 and h < 17.0:
		return "AFTERNOON"
	elif h >= 17.0 and h < 18.75:
		return "SUNSET"
	elif h >= 18.75 and h < 20.0:
		return "EVENING"
	return "NIGHT"

func are_streetlights_on() -> bool:
	return _night_lights_on

func _apply_lighting() -> void:
	var h := time_of_day_hours
	var cloudiness: float = _weather_mgr.cloudiness if _weather_mgr else 0.0

	# Keyframe table: [hour, sun_pitch_deg, sun_color, sun_energy, sky_top, sky_horizon, ambient_color, ambient_energy]
	var kf := _sample_keyframes(h)
	var sun_pitch: float = kf["pitch"]
	var sun_col: Color = kf["sun_col"]
	var sun_eng: float = kf["sun_eng"]
	var sky_top: Color = kf["sky_top"]
	var sky_hor: Color = kf["sky_hor"]
	var amb_col: Color = kf["amb_col"]
	var amb_eng: float = kf["amb_eng"]

	# Weather attenuation (cloudy / rain softens sun & turns sky slate-gray)
	if cloudiness > 0.01:
		sun_eng *= lerpf(1.0, 0.35, cloudiness)
		sky_top = sky_top.lerp(Color(0.36, 0.40, 0.45) if h >= 6.0 and h <= 18.5 else Color(0.06, 0.07, 0.10), cloudiness * 0.85)
		sky_hor = sky_hor.lerp(Color(0.52, 0.56, 0.60) if h >= 6.0 and h <= 18.5 else Color(0.10, 0.12, 0.16), cloudiness * 0.85)
		amb_col = amb_col.lerp(Color(0.58, 0.62, 0.66) if h >= 6.0 and h <= 18.5 else Color(0.16, 0.19, 0.26), cloudiness * 0.65)

	if _sun:
		# Sun travels East (+X) to West (-X)
		var yaw := lerpf(-65.0, 65.0, clampf((h - 6.0) / 12.0, 0.0, 1.0))
		_sun.rotation_degrees = Vector3(sun_pitch, yaw, 0.0)
		_sun.light_color = sun_col
		_sun.light_energy = sun_eng

	if _sky_mat:
		_sky_mat.sky_top_color = sky_top
		_sky_mat.sky_horizon_color = sky_hor
		_sky_mat.ground_bottom_color = sky_hor * 0.45

	if _env:
		_env.ambient_light_color = amb_col
		_env.ambient_light_energy = amb_eng
		_env.fog_light_color = sky_hor
		_env.fog_density = lerpf(0.0007, 0.0018, cloudiness)

	if _cloud_mat and _cloud_mesh and _cloud_mesh.visible:
		_cloud_mat.uv1_offset.x = fmod(_cloud_mat.uv1_offset.x + 0.0012, 1.0)
		var c_alpha := lerpf(0.36, 0.84, cloudiness)
		var c_tint := sky_hor.lerp(Color.WHITE, 0.55)
		_cloud_mat.albedo_color = Color(c_tint.r, c_tint.g, c_tint.b, c_alpha)
	if _cloud_mat_upper and _cloud_mesh_upper and _cloud_mesh_upper.visible:
		_cloud_mat_upper.uv1_offset.x = fmod(_cloud_mat_upper.uv1_offset.x + 0.0005, 1.0)
		var u_alpha := lerpf(0.24, 0.68, cloudiness)
		var u_tint := sky_top.lerp(Color.WHITE, 0.65)
		_cloud_mat_upper.albedo_color = Color(u_tint.r, u_tint.g, u_tint.b, u_alpha)
	if _cloud_mat_cirrus and _cloud_mesh_cirrus and _cloud_mesh_cirrus.visible:
		_cloud_mat_cirrus.uv1_offset.x = fmod(_cloud_mat_cirrus.uv1_offset.x + 0.00025, 1.0)
		var ci_alpha := lerpf(0.16, 0.48, cloudiness)
		var ci_tint := sky_top.lerp(Color.WHITE, 0.72)
		_cloud_mat_cirrus.albedo_color = Color(ci_tint.r, ci_tint.g, ci_tint.b, ci_alpha)

	# Moon & stars visibility at night (fades in smoothly after 18:00, out by 06:15)
	var night_vis := 0.0
	if h >= 18.0:
		night_vis = clampf((h - 18.0) / 1.2, 0.0, 1.0)
	elif h <= 6.2:
		night_vis = clampf((6.2 - h) / 1.2, 0.0, 1.0)
	var clear_night := night_vis * (1.0 - cloudiness * 0.85)
	if _moon_mesh and _moon_mat:
		_moon_mesh.visible = clear_night > 0.02
		_moon_mat.albedo_color = Color(0.96, 0.95, 0.88, clear_night * 0.92)
	if _stars_mm and _stars_mat:
		_stars_mm.visible = clear_night > 0.05
		_stars_mat.albedo_color = Color(0.95, 0.97, 1.0, clear_night * 0.78)

	# Automatic nighttime city lighting (18:15 to 06:00)
	var is_night_window := (h >= 18.25 or h < 6.0)
	if is_night_window != _night_lights_on:
		_night_lights_on = is_night_window
		if JMats.mat_lamp_bulb:
			JMats.mat_lamp_bulb.emission_enabled = is_night_window
		if JMats.mat_glass:
			JMats.mat_glass.emission_enabled = is_night_window
		var hub_target := 1.55 if is_night_window else 0.0
		for l: OmniLight3D in _night_hub_lights:
			l.light_energy = hub_target
			l.visible = is_night_window

func _sample_keyframes(h: float) -> Dictionary:
	# Ordered 24h keyframes for smooth interpolation
	var frames := [
		[0.0,  -55.0, Color(0.45, 0.55, 0.85), 0.25, Color(0.04, 0.06, 0.13), Color(0.09, 0.12, 0.22), Color(0.20, 0.24, 0.36), 0.28],
		[5.5,  -12.0, Color(0.95, 0.52, 0.32), 0.35, Color(0.14, 0.18, 0.34), Color(0.65, 0.42, 0.36), Color(0.38, 0.32, 0.36), 0.34],
		[6.5,  -18.0, Color(1.00, 0.68, 0.42), 0.76, Color(0.28, 0.45, 0.72), Color(0.92, 0.65, 0.46), Color(0.66, 0.56, 0.50), 0.42],
		[9.0,  -42.0, Color(1.00, 0.94, 0.85), 0.96, Color(0.32, 0.58, 0.88), Color(0.76, 0.85, 0.93), Color(0.74, 0.74, 0.71), 0.48],
		[12.5, -68.0, Color(1.00, 0.98, 0.94), 1.02, Color(0.26, 0.56, 0.92), Color(0.78, 0.88, 0.96), Color(0.76, 0.76, 0.74), 0.50],
		[16.0, -40.0, Color(1.00, 0.90, 0.76), 0.98, Color(0.34, 0.56, 0.84), Color(0.82, 0.80, 0.76), Color(0.72, 0.68, 0.64), 0.46],
		[17.75,-15.0, Color(1.00, 0.54, 0.28), 0.72, Color(0.26, 0.30, 0.54), Color(0.94, 0.52, 0.34), Color(0.64, 0.46, 0.42), 0.38],
		[19.25,-28.0, Color(0.45, 0.48, 0.75), 0.30, Color(0.08, 0.11, 0.24), Color(0.22, 0.22, 0.36), Color(0.26, 0.28, 0.40), 0.28],
		[21.0, -55.0, Color(0.45, 0.55, 0.85), 0.25, Color(0.04, 0.06, 0.13), Color(0.09, 0.12, 0.22), Color(0.18, 0.22, 0.34), 0.24],
		[24.0, -55.0, Color(0.45, 0.55, 0.85), 0.25, Color(0.04, 0.06, 0.13), Color(0.09, 0.12, 0.22), Color(0.18, 0.22, 0.34), 0.24]
	]

	for i in range(frames.size() - 1):
		var a: Array = frames[i]
		var b: Array = frames[i + 1]
		if h >= float(a[0]) and h <= float(b[0]):
			var t := (h - float(a[0])) / maxf(0.001, float(b[0]) - float(a[0]))
			return {
				"pitch": lerpf(a[1], b[1], t),
				"sun_col": (a[2] as Color).lerp(b[2] as Color, t),
				"sun_eng": lerpf(a[3], b[3], t),
				"sky_top": (a[4] as Color).lerp(b[4] as Color, t),
				"sky_hor": (a[5] as Color).lerp(b[5] as Color, t),
				"amb_col": (a[6] as Color).lerp(b[6] as Color, t),
				"amb_eng": lerpf(a[7], b[7], t)
			}
	return {
		"pitch": -55.0, "sun_col": Color.WHITE, "sun_eng": 0.25,
		"sky_top": Color(0.04, 0.06, 0.13), "sky_hor": Color(0.09, 0.12, 0.22),
		"amb_col": Color(0.18, 0.22, 0.34), "amb_eng": 0.24
	}
