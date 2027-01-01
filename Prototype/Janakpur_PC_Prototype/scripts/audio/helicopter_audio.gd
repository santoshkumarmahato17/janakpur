extends Node3D
## Spatial 3D Helicopter Audio Controller (Phase 24).
## Handles main rotor, tail rotor, wind rush, landing contact, and engine shutdown.

var _rotor_player: AudioStreamPlayer3D = null
var _tail_player: AudioStreamPlayer3D = null
var _wind_player: AudioStreamPlayer = null
var _was_airborne: bool = false

func _ready() -> void:
	_rotor_player = AudioStreamPlayer3D.new()
	_rotor_player.bus = "SFX"
	_rotor_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_rotor_player.unit_size = 6.0
	_rotor_player.max_distance = 120.0
	_rotor_player.volume_db = -18.0
	add_child(_rotor_player)

	_tail_player = AudioStreamPlayer3D.new()
	_tail_player.bus = "SFX"
	_tail_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_tail_player.unit_size = 4.0
	_tail_player.max_distance = 80.0
	_tail_player.volume_db = -24.0
	add_child(_tail_player)

	_wind_player = AudioStreamPlayer.new()
	_wind_player.bus = "Ambient"
	_wind_player.volume_db = -30.0
	add_child(_wind_player)

	var am := get_node_or_null("/root/AudioManager")
	if am:
		var r_clip = am.get_clip("heli_rotor")
		if r_clip:
			_rotor_player.stream = r_clip
		var t_clip = am.get_clip("heli_tail")
		if t_clip:
			_tail_player.stream = t_clip
		var w_clip = am.get_clip("plane_wind")
		if w_clip:
			_wind_player.stream = w_clip

func update_audio(rotor_norm: float, speed_kmh: float, is_airborne: bool, active: bool) -> void:
	if _rotor_player == null:
		return
	if not active and rotor_norm <= 0.05:
		if _rotor_player.playing:
			_rotor_player.stop()
		if _tail_player and _tail_player.playing:
			_tail_player.stop()
		if _wind_player and _wind_player.playing:
			_wind_player.stop()
		return

	if _rotor_player.stream and not _rotor_player.playing:
		_rotor_player.play()
	_rotor_player.pitch_scale = lerpf(0.55, 1.35, rotor_norm)
	_rotor_player.volume_db = lerpf(-22.0, -7.0, rotor_norm)

	if _tail_player and _tail_player.stream:
		if not _tail_player.playing:
			_tail_player.play()
		_tail_player.pitch_scale = lerpf(0.65, 1.30, rotor_norm)
		_tail_player.volume_db = lerpf(-28.0, -16.0, rotor_norm)

	if _wind_player and _wind_player.stream:
		if is_airborne and speed_kmh > 30.0:
			if not _wind_player.playing:
				_wind_player.play()
			_wind_player.volume_db = lerpf(-28.0, -12.0, clampf((speed_kmh - 30.0) / 100.0, 0.0, 1.0))
		elif _wind_player.playing:
			_wind_player.stop()

	if _was_airborne and not is_airborne:
		var am := get_node_or_null("/root/AudioManager")
		if am:
			am.play_sfx_3d("plane_touchdown", global_position, -10.0, 0.9, 65.0)
	_was_airborne = is_airborne

func play_shutdown() -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx_3d("engine_off", global_position, -10.0, 0.85, 60.0)
