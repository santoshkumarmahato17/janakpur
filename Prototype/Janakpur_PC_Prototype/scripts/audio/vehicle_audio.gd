extends Node3D
## Spatial 3D Vehicle Audio Controller (Phase 20).
## Supports Sedan, Motorcycle, E-Rickshaw, and AI Traffic with speed-reactive pitch,
## braking squeal, horn, and engine shutdown.

var _engine_player: AudioStreamPlayer3D = null
var _horn_clip: String = "horn_car"
var _was_braking: bool = false
var _brake_cd: float = 0.0
var _horn_cd: float = 0.0
var _is_traffic: bool = false

func setup(engine_clip: String, horn_clip: String, is_traffic: bool = false) -> void:
	_horn_clip = horn_clip
	_is_traffic = is_traffic
	if _engine_player == null:
		_engine_player = AudioStreamPlayer3D.new()
		_engine_player.bus = "SFX"
		_engine_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		_engine_player.unit_size = 4.0
		_engine_player.max_distance = 40.0 if is_traffic else 55.0
		_engine_player.volume_db = -20.0
		add_child(_engine_player)

	var am := get_node_or_null("/root/AudioManager")
	if am:
		var st = am.get_clip(engine_clip)
		if st:
			_engine_player.stream = st

func update_state(speed_kmh: float, is_braking: bool, engine_running: bool, delta: float) -> void:
	if _brake_cd > 0.0:
		_brake_cd -= delta
	if _horn_cd > 0.0:
		_horn_cd -= delta

	if _engine_player == null or _engine_player.stream == null:
		return

	if not engine_running:
		if _engine_player.playing:
			_engine_player.stop()
		return

	if not _engine_player.playing:
		_engine_player.play()

	var t := clampf(absf(speed_kmh) / 70.0, 0.0, 1.0)
	_engine_player.pitch_scale = lerpf(0.85, 1.65, t)
	var base_db := -24.0 if _is_traffic else -17.0
	var peak_db := -14.0 if _is_traffic else -7.0
	_engine_player.volume_db = lerpf(base_db, peak_db, t)

	if is_braking and not _was_braking and absf(speed_kmh) > 10.0 and _brake_cd <= 0.0:
		_brake_cd = 1.2
		var am := get_node_or_null("/root/AudioManager")
		if am:
			am.play_sfx_3d("brake_squeal", global_position, -14.0, 1.0, 40.0)
	_was_braking = is_braking

func play_horn() -> void:
	if _horn_cd > 0.0:
		return
	_horn_cd = 0.5
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx_3d(_horn_clip, global_position, -8.0, 1.0, 55.0)

func play_engine_shutdown() -> void:
	if _engine_player and _engine_player.playing:
		_engine_player.stop()
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx_3d("engine_off", global_position, -12.0, 1.0, 35.0)
