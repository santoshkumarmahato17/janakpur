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

func _ready() -> void:
	JMats.ensure_initialized()
	_create_rain_particles()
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

func set_weather(state: WeatherState, instant: bool = false) -> void:
	current_weather = state
	match state:
		WeatherState.CLEAR:
			_target_cloudiness = 0.0
			_target_wetness = 0.0
			_rain_particles.emitting = false
		WeatherState.CLOUDY:
			_target_cloudiness = 0.75
			_target_wetness = 0.0
			_rain_particles.emitting = false
		WeatherState.LIGHT_RAIN:
			_target_cloudiness = 0.85
			_target_wetness = 0.65
			_rain_particles.amount = 220
			_rain_particles.emitting = true
		WeatherState.HEAVY_RAIN:
			_target_cloudiness = 1.0
			_target_wetness = 1.0
			_rain_particles.amount = 420
			_rain_particles.emitting = true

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

	# Keep rain box centered above the active camera
	if _rain_particles.emitting:
		var cam := get_viewport().get_camera_3d()
		if cam:
			var target_pos := cam.global_position + Vector3(0.0, 14.0, 0.0)
			if _rain_particles.global_position.distance_squared_to(target_pos) > 2.25:
				_rain_particles.global_position = target_pos
	elif not changed:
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
