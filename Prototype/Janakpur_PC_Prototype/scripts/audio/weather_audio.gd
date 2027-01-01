extends Node3D
## Weather Audio Controller integrating with WeatherManager (Phase 12 & 20).
## Smoothly transitions outdoor, wind, light rain, heavy rain, and occasional thunder.

var _weather_mgr: Node3D = null
var _loop_player: AudioStreamPlayer = null
var _current_clip: String = ""
var _thunder_timer: float = 12.0
var _check_timer: float = 0.0

func _ready() -> void:
	_weather_mgr = get_node_or_null("../WeatherManager")
	_loop_player = AudioStreamPlayer.new()
	_loop_player.name = "WeatherLoopPlayer"
	_loop_player.bus = "Ambient"
	_loop_player.volume_db = -18.0
	add_child(_loop_player)
	_sync_weather_audio()

func _process(delta: float) -> void:
	_check_timer += delta
	if _check_timer >= 0.4:
		_check_timer = 0.0
		_sync_weather_audio()

	if _weather_mgr and _weather_mgr.current_weather == _weather_mgr.WeatherState.HEAVY_RAIN:
		_thunder_timer -= delta
		if _thunder_timer <= 0.0:
			_thunder_timer = randf_range(12.0, 22.0)
			var am := get_node_or_null("/root/AudioManager")
			if am:
				am.play_sfx_2d("thunder", -12.0, randf_range(0.85, 1.05), "Ambient")

func _sync_weather_audio() -> void:
	if _weather_mgr == null or _loop_player == null:
		return
	var target_clip := "outdoor_clear"
	var target_db := -22.0
	match _weather_mgr.current_weather:
		_weather_mgr.WeatherState.CLEAR:
			target_clip = "outdoor_clear"
			target_db = -24.0
		_weather_mgr.WeatherState.CLOUDY:
			target_clip = "wind_cloudy"
			target_db = -18.0
		_weather_mgr.WeatherState.LIGHT_RAIN:
			target_clip = "rain_light"
			target_db = -13.0
		_weather_mgr.WeatherState.HEAVY_RAIN:
			target_clip = "rain_heavy"
			target_db = -9.0

	if target_clip != _current_clip:
		_current_clip = target_clip
		var am := get_node_or_null("/root/AudioManager")
		if am:
			var st = am.get_clip(target_clip)
			if st:
				_loop_player.stream = st
				_loop_player.play()
	_loop_player.volume_db = lerpf(_loop_player.volume_db, target_db, 0.35)
