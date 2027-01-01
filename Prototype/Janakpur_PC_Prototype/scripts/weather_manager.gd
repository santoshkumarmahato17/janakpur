extends Node3D
## Modular Weather Manager for Janakpur Open World (Phase 12).
## Supports CLEAR, CLOUDY, LIGHT_RAIN, and HEAVY_RAIN with smooth cloudiness,
## lightweight camera-following CPUParticles3D rain, and wet-road/pond response.

const JMats := preload("res://scripts/janakpur_materials.gd")

enum WeatherState { CLEAR, CLOUDY, LIGHT_RAIN, HEAVY_RAIN }

@export var current_weather: WeatherState = WeatherState.CLEAR
@export var transition_speed: float = 0.35

var cloudiness: float = 0.0
var wetness: float = 0.0

var _target_cloudiness: float = 0.0
var _target_wetness: float = 0.0
var _rain_particles: CPUParticles3D = null
var _rain_mat: StandardMaterial3D = null
var _mist_particles: CPUParticles3D = null
var _dust_particles: CPUParticles3D = null
var _particle_scale: float = 1.0

func _ready() -> void:
	JMats.ensure_initialized()
	_create_rain_particles()
	_create_env_particles()
	set_weather(current_weather, true)

func _create_rain_particles() -> void:
	_rain_particles = CPUParticles3D.new()
	_rain_particles.name = "RainParticles"
	_rain_particles.amount = 220
	_rain_particles.lifetime = 0.75
	_rain_particles.preprocess = 0.5
	_rain_particles.emitting = false
	_rain_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_rain_particles.emission_box_extents = Vector3(22.0, 1.0, 22.0)
	_rain_particles.direction = Vector3(0.08, -1.0, 0.04)
	_rain_particles.spread = 3.0
	_rain_particles.initial_velocity_min = 18.0
	_rain_particles.initial_velocity_max = 24.0
	_rain_particles.gravity = Vector3(0, -9.8, 0)

	var streak := BoxMesh.new()
	streak.size = Vector3(0.025, 0.95, 0.025)
	_rain_mat = StandardMaterial3D.new()
	_rain_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_rain_mat.albedo_color = Color(0.78, 0.86, 0.95, 0.55)
	_rain_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	streak.material = _rain_mat
	_rain_particles.mesh = streak
	add_child(_rain_particles)

func _create_env_particles() -> void:
	# Lightweight camera-following rain mist / splash
	_mist_particles = CPUParticles3D.new()
	_mist_particles.name = "RainMistParticles"
	_mist_particles.amount = 45
	_mist_particles.lifetime = 0.55
	_mist_particles.emitting = false
	_mist_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_mist_particles.emission_box_extents = Vector3(14.0, 0.3, 14.0)
	_mist_particles.direction = Vector3(0.0, 1.0, 0.0)
	_mist_particles.spread = 35.0
	_mist_particles.initial_velocity_min = 0.6
	_mist_particles.initial_velocity_max = 1.6
	_mist_particles.gravity = Vector3(0, -1.8, 0)
	var mm := BoxMesh.new()
	mm.size = Vector3(0.09, 0.09, 0.09)
	var m_mat := StandardMaterial3D.new()
	m_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m_mat.albedo_color = Color(0.84, 0.90, 0.98, 0.35)
	m_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mm.material = m_mat
	_mist_particles.mesh = mm
	add_child(_mist_particles)

	# Subtle warm daytime floating dust motes
	_dust_particles = CPUParticles3D.new()
	_dust_particles.name = "EnvDustParticles"
	_dust_particles.amount = 36
	_dust_particles.lifetime = 3.2
	_dust_particles.emitting = true
	_dust_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_dust_particles.emission_box_extents = Vector3(16.0, 3.5, 16.0)
	_dust_particles.direction = Vector3(1.0, 0.15, 0.3)
	_dust_particles.spread = 25.0
	_dust_particles.initial_velocity_min = 0.35
	_dust_particles.initial_velocity_max = 0.9
	_dust_particles.gravity = Vector3(0, 0.05, 0)
	var dm := BoxMesh.new()
	dm.size = Vector3(0.05, 0.05, 0.05)
	var d_mat := StandardMaterial3D.new()
	d_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	d_mat.albedo_color = Color(0.96, 0.90, 0.76, 0.32)
	d_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	dm.material = d_mat
	_dust_particles.mesh = dm
	add_child(_dust_particles)

func set_particle_quality_scale(scale_val: float) -> void:
	_particle_scale = clampf(scale_val, 0.25, 1.0)
	var allow_extra := _particle_scale >= 0.5
	var base_rain := 420 if current_weather == WeatherState.HEAVY_RAIN else 220
	if _rain_particles:
		_rain_particles.amount = maxi(40, int(float(base_rain) * _particle_scale))
	if _mist_particles:
		_mist_particles.amount = maxi(12, int(45.0 * _particle_scale))
		_mist_particles.visible = allow_extra
		if not allow_extra:
			_mist_particles.emitting = false
	if _dust_particles:
		_dust_particles.amount = maxi(10, int(36.0 * _particle_scale))
		_dust_particles.visible = allow_extra
		if not allow_extra:
			_dust_particles.emitting = false
		elif int(current_weather) <= 1:
			_dust_particles.emitting = true

func set_weather(state: WeatherState, instant: bool = false) -> void:
	current_weather = state
	match state:
		WeatherState.CLEAR:
			_target_cloudiness = 0.0
			_target_wetness = 0.0
			_rain_particles.emitting = false
			if _mist_particles: _mist_particles.emitting = false
			if _dust_particles: _dust_particles.emitting = true
		WeatherState.CLOUDY:
			_target_cloudiness = 0.75
			_target_wetness = 0.0
			_rain_particles.emitting = false
			if _mist_particles: _mist_particles.emitting = false
			if _dust_particles: _dust_particles.emitting = true
		WeatherState.LIGHT_RAIN:
			_target_cloudiness = 0.85
			_target_wetness = 0.65
			_rain_particles.amount = maxi(40, int(220.0 * _particle_scale))
			_rain_particles.emitting = true
			if _mist_particles: _mist_particles.emitting = true
			if _dust_particles: _dust_particles.emitting = false
		WeatherState.HEAVY_RAIN:
			_target_cloudiness = 1.0
			_target_wetness = 1.0
			_rain_particles.amount = maxi(60, int(420.0 * _particle_scale))
			_rain_particles.emitting = true
			if _mist_particles: _mist_particles.emitting = true
			if _dust_particles: _dust_particles.emitting = false

	if instant:
		cloudiness = _target_cloudiness
		wetness = _target_wetness
		_apply_wet_surface_materials()
	set_process(_rain_particles.emitting or not is_equal_approx(cloudiness, _target_cloudiness) or not is_equal_approx(wetness, _target_wetness))

func cycle_weather() -> void:
	var next := (int(current_weather) + 1) % 4
	set_weather(next as WeatherState, false)

func get_weather_name() -> String:
	match current_weather:
		WeatherState.CLEAR: return "CLEAR"
		WeatherState.CLOUDY: return "CLOUDY"
		WeatherState.LIGHT_RAIN: return "LIGHT RAIN"
		WeatherState.HEAVY_RAIN: return "HEAVY RAIN"
	return "UNKNOWN"

func _process(delta: float) -> void:
	var changed := false
	if not is_equal_approx(cloudiness, _target_cloudiness):
		cloudiness = move_toward(cloudiness, _target_cloudiness, transition_speed * delta)
		changed = true
	if not is_equal_approx(wetness, _target_wetness):
		wetness = move_toward(wetness, _target_wetness, transition_speed * delta * 0.6)
		changed = true
	if changed:
		_apply_wet_surface_materials()

	# Keep rain & env particles centered near the active camera (update only when moved > 2.5m)
	var cam := get_viewport().get_camera_3d()
	if cam:
		var cpos := cam.global_position
		if _rain_particles.emitting:
			var target_pos := cpos + Vector3(0.0, 14.0, 0.0)
			if _rain_particles.global_position.distance_squared_to(target_pos) > 6.25:
				_rain_particles.global_position = target_pos
		if _mist_particles and _mist_particles.emitting:
			var m_pos := Vector3(cpos.x, 0.4, cpos.z)
			if _mist_particles.global_position.distance_squared_to(m_pos) > 6.25:
				_mist_particles.global_position = m_pos
		if _dust_particles and _dust_particles.emitting:
			var d_pos := cpos + Vector3(0.0, 1.5, 0.0)
			if _dust_particles.global_position.distance_squared_to(d_pos) > 6.25:
				_dust_particles.global_position = d_pos
	if not _rain_particles.emitting and not (_dust_particles and _dust_particles.emitting) and not changed:
		set_process(false)

func _apply_wet_surface_materials() -> void:
	if JMats.mat_asphalt:
		# Wet road: slightly darker, smoother specular highlight without mirror shine
		JMats.mat_asphalt.roughness = lerpf(0.92, 0.28, wetness)
		JMats.mat_asphalt.metallic = lerpf(0.0, 0.16, wetness)
		var v := lerpf(1.0, 0.62, wetness)
		JMats.mat_asphalt.albedo_color = Color(v, v, v)
	if JMats.mat_water:
		JMats.mat_water.albedo_color = Color(0.10, 0.38, 0.52).lerp(Color(0.08, 0.26, 0.36), cloudiness * 0.7)
		JMats.mat_water.roughness = lerpf(0.14, 0.08, wetness)
