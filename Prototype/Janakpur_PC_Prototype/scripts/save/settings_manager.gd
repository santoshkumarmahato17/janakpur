extends Node
## Persistent Game Settings Manager using user://settings.cfg.
## Applies real Graphics, Audio, and Gameplay settings to the active scene.

const SETTINGS_PATH := "user://settings.cfg"

var quality_preset: int = 1 # 0=Low, 1=Medium, 2=High
var render_scale: float = 1.0
var shadows_enabled: bool = true
var view_distance: float = 450.0
var fullscreen: bool = false
var vsync: bool = false

var master_volume: float = 1.0
var music_volume: float = 0.8
var sfx_volume: float = 1.0
var ambient_volume: float = 0.9

var mouse_sensitivity: float = 0.0025
var camera_distance: float = 5.5

func _ready() -> void:
	load_settings()
	apply_display_and_audio()

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	quality_preset = int(cfg.get_value("graphics", "quality_preset", 1))
	render_scale = clampf(float(cfg.get_value("graphics", "render_scale", 1.0)), 0.65, 1.0)
	shadows_enabled = bool(cfg.get_value("graphics", "shadows_enabled", true))
	view_distance = clampf(float(cfg.get_value("graphics", "view_distance", 450.0)), 220.0, 450.0)
	fullscreen = bool(cfg.get_value("graphics", "fullscreen", false))
	vsync = bool(cfg.get_value("graphics", "vsync", false))

	master_volume = clampf(float(cfg.get_value("audio", "master_volume", 1.0)), 0.0, 1.0)
	music_volume = clampf(float(cfg.get_value("audio", "music_volume", 0.8)), 0.0, 1.0)
	sfx_volume = clampf(float(cfg.get_value("audio", "sfx_volume", 1.0)), 0.0, 1.0)
	ambient_volume = clampf(float(cfg.get_value("audio", "ambient_volume", 0.9)), 0.0, 1.0)

	mouse_sensitivity = clampf(float(cfg.get_value("gameplay", "mouse_sensitivity", 0.0025)), 0.001, 0.006)
	camera_distance = clampf(float(cfg.get_value("gameplay", "camera_distance", 5.5)), 2.5, 9.5)

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("graphics", "quality_preset", quality_preset)
	cfg.set_value("graphics", "render_scale", render_scale)
	cfg.set_value("graphics", "shadows_enabled", shadows_enabled)
	cfg.set_value("graphics", "view_distance", view_distance)
	cfg.set_value("graphics", "fullscreen", fullscreen)
	cfg.set_value("graphics", "vsync", vsync)

	cfg.set_value("audio", "master_volume", master_volume)
	cfg.set_value("audio", "music_volume", music_volume)
	cfg.set_value("audio", "sfx_volume", sfx_volume)
	cfg.set_value("audio", "ambient_volume", ambient_volume)

	cfg.set_value("gameplay", "mouse_sensitivity", mouse_sensitivity)
	cfg.set_value("gameplay", "camera_distance", camera_distance)
	cfg.save(SETTINGS_PATH)

func apply_quality_preset(preset: int) -> void:
	quality_preset = clampi(preset, 0, 2)
	match quality_preset:
		0: # Low (sharp clarity, minimal shadows/particles)
			render_scale = 0.85
			shadows_enabled = false
			view_distance = 340.0
		1: # Medium
			render_scale = 0.95
			shadows_enabled = true
			view_distance = 400.0
		2: # High
			render_scale = 1.0
			shadows_enabled = true
			view_distance = 480.0

func apply_display_and_audio() -> void:
	var args := OS.get_cmdline_user_args()
	var is_auto := false
	for a in args:
		if a.begins_with("--auto-"):
			is_auto = true
			break
	if not is_auto:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if vsync else DisplayServer.VSYNC_DISABLED)
	if get_viewport():
		get_viewport().scaling_3d_scale = render_scale

	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.apply_bus_volumes()
	else:
		var master_idx := AudioServer.get_bus_index("Master")
		if master_idx >= 0:
			AudioServer.set_bus_volume_db(master_idx, linear_to_db(maxf(0.001, master_volume)))
			AudioServer.set_bus_mute(master_idx, master_volume <= 0.001)

func apply_to_world(world: Node) -> void:
	apply_display_and_audio()
	if world == null:
		return
	var sun := world.get_node_or_null("Environment/SunLight") as DirectionalLight3D
	if sun:
		sun.shadow_enabled = shadows_enabled
		sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
		sun.directional_shadow_max_distance = 45.0 if quality_preset == 0 else (90.0 if quality_preset == 1 else 135.0)
		sun.shadow_bias = 0.04 if quality_preset <= 1 else 0.03
		sun.shadow_normal_bias = 1.5
	var w_env := world.get_node_or_null("Environment/WorldEnvironment") as WorldEnvironment
	if w_env and w_env.environment:
		w_env.environment.fog_enabled = (quality_preset >= 1)
	var probe := world.get_node_or_null("Environment/CityReflectionProbe") as ReflectionProbe
	if probe:
		probe.visible = (quality_preset >= 1)
	var dn_mgr := world.get_node_or_null("DayNightManager")
	if dn_mgr:
		if dn_mgr.get("_cloud_mesh"):
			dn_mgr._cloud_mesh.visible = (quality_preset >= 1)
		if dn_mgr.get("_cloud_mesh_upper"):
			dn_mgr._cloud_mesh_upper.visible = (quality_preset >= 1)
		if dn_mgr.get("_cloud_mesh_cirrus"):
			dn_mgr._cloud_mesh_cirrus.visible = (quality_preset >= 2)
	var w_mgr := world.get_node_or_null("WeatherManager")
	if w_mgr and w_mgr.has_method("set_particle_quality_scale"):
		var p_scale := 0.35 if quality_preset == 0 else (0.75 if quality_preset == 1 else 1.0)
		w_mgr.set_particle_quality_scale(p_scale)
	var player := world.get_node_or_null("Player")
	if player and player.has_node("CameraPivot"):
		var cam_rig := player.get_node("CameraPivot")
		cam_rig.mouse_sensitivity = mouse_sensitivity
		cam_rig.set_camera_distance(camera_distance)
		var cam := cam_rig.get_node_or_null("SpringArm3D/Camera3D") as Camera3D
		if cam:
			cam.far = view_distance
