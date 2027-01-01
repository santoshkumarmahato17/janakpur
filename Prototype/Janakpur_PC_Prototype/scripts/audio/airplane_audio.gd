extends Node3D
## Spatial 3D Airplane Audio Controller (Phase 23).
## Handles engine/propeller pitch & volume, wind rush, touchdown, braking, and shutdown.

var _engine_player: AudioStreamPlayer3D = null
var _wind_player: AudioStreamPlayer = null
var _was_airborne: bool = false
var _was_braking: bool = false

func _ready() -> void:
	_engine_player = AudioStreamPlayer3D.new()
	_engine_player.bus = "SFX"
	_engine_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_engine_player.unit_size = 6.0
	_engine_player.max_distance = 120.0
	_engine_player.volume_db = -18.0
	add_child(_engine_player)

	_wind_player = AudioStreamPlayer.new()
	_wind_player.bus = "Ambient"
	_wind_player.volume_db = -30.0
	add_child(_wind_player)

	var am := get_node_or_null("/root/AudioManager")
	if am:
		var eng = am.get_clip("plane_engine")
		if eng:
			_engine_player.stream = eng
		var wnd = am.get_clip("plane_wind")
		if wnd:
			_wind_player.stream = wnd

func update_audio(throttle: float, airspeed_kmh: float, is_airborne: bool, is_braking: bool, active: bool) -> void:
	if _engine_player == null:
		return
	if not active:
		if _engine_player.playing:
			_engine_player.stop()
		if _wind_player and _wind_player.playing:
			_wind_player.stop()
		return

	if _engine_player.stream and not _engine_player.playing:
		_engine_player.play()
	_engine_player.pitch_scale = lerpf(0.78, 1.75, clampf(throttle, 0.0, 1.0))
	_engine_player.volume_db = lerpf(-18.0, -6.0, clampf(throttle, 0.0, 1.0))

	if _wind_player and _wind_player.stream:
		if airspeed_kmh > 45.0:
			if not _wind_player.playing:
				_wind_player.play()
			var wt := clampf((airspeed_kmh - 45.0) / 140.0, 0.0, 1.0)
			_wind_player.volume_db = lerpf(-28.0, -10.0, wt)
		elif _wind_player.playing:
			_wind_player.stop()

	if _was_airborne and not is_airborne:
		var am := get_node_or_null("/root/AudioManager")
		if am:
			am.play_sfx_3d("plane_touchdown", global_position, -8.0, 1.0, 80.0)
	_was_airborne = is_airborne

	if is_braking and not _was_braking and not is_airborne and airspeed_kmh > 15.0:
		var am := get_node_or_null("/root/AudioManager")
		if am:
			am.play_sfx_3d("brake_squeal", global_position, -12.0, 0.9, 60.0)
	_was_braking = is_braking

func play_shutdown() -> void:
	if _engine_player and _engine_player.playing:
		_engine_player.stop()
	if _wind_player and _wind_player.playing:
		_wind_player.stop()
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx_3d("engine_off", global_position, -10.0, 0.85, 60.0)
