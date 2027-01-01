extends Node
## Reusable Spatial & Pooled AudioManager (Phase 20).
## Configures Master, Music, SFX, and Ambient buses, generates original
## procedural AudioStreamWAV clips in memory, and pools 2D/3D players.

const SAMPLE_RATE: int = 22050

var _clips: Dictionary = {} # String -> AudioStreamWAV
var _pool_2d: Array[AudioStreamPlayer] = []
var _pool_3d: Array[AudioStreamPlayer3D] = []
var _music_player: AudioStreamPlayer = null
var _idx_2d: int = 0
var _idx_3d: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_audio_buses()
	_init_pools()
	_generate_procedural_library()
	apply_bus_volumes()

func _ensure_audio_buses() -> void:
	for bus_name: String in ["Music", "SFX", "Ambient"]:
		if AudioServer.get_bus_index(bus_name) == -1:
			var idx := AudioServer.bus_count
			AudioServer.add_bus(idx)
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, "Master")

func apply_bus_volumes() -> void:
	var sm := get_node_or_null("/root/SettingsManager")
	if sm == null:
		return
	_set_bus_linear("Master", sm.master_volume)
	_set_bus_linear("Music", sm.music_volume)
	_set_bus_linear("SFX", sm.sfx_volume)
	_set_bus_linear("Ambient", sm.ambient_volume)

func _set_bus_linear(bus_name: String, linear_val: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	var v := clampf(linear_val, 0.0, 1.0)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(0.0005, v)))
	AudioServer.set_bus_mute(idx, v <= 0.001)

func _init_pools() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	_music_player.bus = "Music"
	add_child(_music_player)

	for i in 8:
		var p2 := AudioStreamPlayer.new()
		p2.name = "Pool2D_%d" % i
		p2.bus = "SFX"
		add_child(p2)
		_pool_2d.append(p2)

		var p3 := AudioStreamPlayer3D.new()
		p3.name = "Pool3D_%d" % i
		p3.bus = "SFX"
		p3.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		p3.unit_size = 4.0
		p3.max_distance = 60.0
		add_child(p3)
		_pool_3d.append(p3)

func get_clip(clip_name: String) -> AudioStreamWAV:
	return _clips.get(clip_name, null) as AudioStreamWAV

func has_clip(clip_name: String) -> bool:
	return _clips.has(clip_name)

func play_sfx_2d(clip_name: String, vol_db: float = -6.0, pitch: float = 1.0, bus_name: String = "SFX") -> void:
	var stream := get_clip(clip_name)
	if stream == null or _pool_2d.is_empty():
		return
	var p := _pool_2d[_idx_2d]
	_idx_2d = (_idx_2d + 1) % _pool_2d.size()
	p.stream = stream
	p.bus = bus_name
	p.volume_db = clampf(vol_db, -40.0, 0.0)
	p.pitch_scale = clampf(pitch, 0.5, 2.0)
	p.play()

func play_sfx_3d(clip_name: String, world_pos: Vector3, vol_db: float = -6.0, pitch: float = 1.0, max_dist: float = 55.0, bus_name: String = "SFX") -> void:
	var stream := get_clip(clip_name)
	if stream == null or _pool_3d.is_empty():
		return
	var p := _pool_3d[_idx_3d]
	_idx_3d = (_idx_3d + 1) % _pool_3d.size()
	p.stream = stream
	p.bus = bus_name
	p.global_position = world_pos
	p.max_distance = max_dist
	p.volume_db = clampf(vol_db, -40.0, 0.0)
	p.pitch_scale = clampf(pitch, 0.5, 2.0)
	p.play()

func play_music(clip_name: String, vol_db: float = -16.0) -> void:
	var stream := get_clip(clip_name)
	if stream == null or _music_player == null:
		return
	if _music_player.stream == stream and _music_player.playing:
		return
	_music_player.stream = stream
	_music_player.volume_db = vol_db
	_music_player.play()

func stop_music() -> void:
	if _music_player and _music_player.playing:
		_music_player.stop()

func _generate_procedural_library() -> void:
	# Engine & Motor Loops
	_clips["sedan_engine"] = _make_engine_loop(0.35, 62.0, 124.0, 0.12, true)
	_clips["moto_engine"] = _make_engine_loop(0.28, 95.0, 190.0, 0.18, true)
	_clips["erick_motor"] = _make_sine_loop(0.35, 220.0, 440.0, 0.08, true)
	_clips["plane_engine"] = _make_engine_loop(0.32, 74.0, 148.0, 0.14, true)
	_clips["plane_prop"] = _make_noise_loop(0.35, 0.12, 0.72)
	_clips["plane_wind"] = _make_noise_loop(1.0, 0.14, 0.85)
	_clips["plane_touchdown"] = _make_noise_burst(0.22, 0.22, 0.6)
	_clips["heli_rotor"] = _make_engine_loop(0.24, 34.0, 68.0, 0.18, true)
	_clips["heli_tail"] = _make_engine_loop(0.20, 120.0, 240.0, 0.08, true)

	# Horns & Vehicle SFX
	_clips["horn_car"] = _make_dual_tone(0.32, 392.0, 493.88, 0.22)
	_clips["horn_moto"] = _make_dual_tone(0.22, 587.33, 587.33, 0.18)
	_clips["horn_erick"] = _make_dual_tone(0.24, 659.25, 783.99, 0.18)
	_clips["brake_squeal"] = _make_noise_burst(0.26, 0.14, 0.4)
	_clips["engine_off"] = _make_sweep(0.35, 110.0, 38.0, 0.16)

	# Footsteps, UI, Bell, Chime
	_clips["footstep"] = _make_noise_burst(0.08, 0.14, 0.7)
	_clips["npc_greet"] = _make_chime(0.28, 523.25, 659.25, 0.16)
	_clips["temple_bell"] = _make_bell(1.4, 440.0, 0.22)
	_clips["mission_chime"] = _make_chime(0.42, 523.25, 783.99, 0.22)
	_clips["ui_click"] = _make_chime(0.07, 740.0, 880.0, 0.15)
	_clips["ui_start"] = _make_chime(0.35, 440.0, 659.25, 0.20)
	_clips["thunder"] = _make_noise_burst(1.2, 0.25, 0.92)

	# Ambient & Weather Loops
	_clips["outdoor_clear"] = _make_noise_loop(1.2, 0.04, 0.92)
	_clips["wind_cloudy"] = _make_noise_loop(1.4, 0.09, 0.88)
	_clips["rain_light"] = _make_noise_loop(1.2, 0.14, 0.65)
	_clips["rain_heavy"] = _make_noise_loop(1.2, 0.24, 0.45)
	_clips["market_ambience"] = _make_noise_loop(1.3, 0.10, 0.80)
	_clips["menu_ambience"] = _make_pad_loop(2.0, 196.0, 293.66, 0.10)

func _build_wav(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var n := samples.size()
	var bytes := PackedByteArray()
	bytes.resize(n * 2)
	for i in n:
		var s := clampf(samples[i], -0.95, 0.95)
		var v := int(round(s * 32767.0))
		bytes[i * 2] = v & 0xFF
		bytes[i * 2 + 1] = (v >> 8) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = SAMPLE_RATE
	wav.stereo = false
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = n
	return wav

func _make_engine_loop(dur: float, f1: float, f2: float, amp: float, loop: bool) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / float(SAMPLE_RATE)
		out[i] = (sin(TAU * f1 * t) * 0.65 + sin(TAU * f2 * t) * 0.35) * amp
	return _build_wav(out, loop)

func _make_sine_loop(dur: float, f1: float, f2: float, amp: float, loop: bool) -> AudioStreamWAV:
	return _make_engine_loop(dur, f1, f2, amp, loop)

func _make_dual_tone(dur: float, f1: float, f2: float, amp: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / float(SAMPLE_RATE)
		var env := minf(1.0, t / 0.02) * minf(1.0, (dur - t) / 0.04)
		out[i] = (sin(TAU * f1 * t) * 0.5 + sin(TAU * f2 * t) * 0.5) * amp * env
	return _build_wav(out, false)

func _make_sweep(dur: float, f_start: float, f_end: float, amp: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in n:
		var u := float(i) / float(n)
		var f := lerpf(f_start, f_end, u)
		phase += TAU * f / float(SAMPLE_RATE)
		out[i] = sin(phase) * amp * (1.0 - u)
	return _build_wav(out, false)

func _make_chime(dur: float, f1: float, f2: float, amp: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var half := n / 2
	for i in n:
		var t := float(i) / float(SAMPLE_RATE)
		var f := f1 if i < half else f2
		var env := exp(-t * 5.0)
		out[i] = sin(TAU * f * t) * amp * env
	return _build_wav(out, false)

func _make_bell(dur: float, f: float, amp: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / float(SAMPLE_RATE)
		var env := exp(-t * 2.4)
		out[i] = (sin(TAU * f * t) * 0.65 + sin(TAU * f * 2.02 * t) * 0.35) * amp * env
	return _build_wav(out, false)

func _make_noise_burst(dur: float, amp: float, lp: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var prev := 0.0
	for i in n:
		var u := float(i) / float(n)
		var rnd := randf_range(-1.0, 1.0)
		prev = lerpf(rnd, prev, lp)
		out[i] = prev * amp * (1.0 - u)
	return _build_wav(out, false)

func _make_noise_loop(dur: float, amp: float, lp: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	var prev := 0.0
	for i in n:
		var rnd := randf_range(-1.0, 1.0)
		prev = lerpf(rnd, prev, lp)
		out[i] = prev * amp
	return _build_wav(out, true)

func _make_pad_loop(dur: float, f1: float, f2: float, amp: float) -> AudioStreamWAV:
	var n := int(dur * SAMPLE_RATE)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in n:
		var t := float(i) / float(SAMPLE_RATE)
		out[i] = (sin(TAU * f1 * t) * 0.6 + sin(TAU * f2 * t) * 0.4) * amp
	return _build_wav(out, true)
