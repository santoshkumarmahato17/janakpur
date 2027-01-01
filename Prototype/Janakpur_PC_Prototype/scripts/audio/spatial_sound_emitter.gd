extends Node3D
## Reusable Spatial 3D Sound Emitter with distance attenuation and optional interval triggers.

@export var clip_name: String = ""
@export var looping_stream: bool = true
@export var max_distance: float = 80.0
@export var base_volume_db: float = -12.0
@export var bus_name: String = "Ambient"
@export var trigger_interval: float = 16.0

var _player3d: AudioStreamPlayer3D = null
var _timer: float = 0.0
var _active: bool = true

func _ready() -> void:
	_player3d = AudioStreamPlayer3D.new()
	_player3d.bus = bus_name
	_player3d.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_player3d.unit_size = 6.0
	_player3d.max_distance = max_distance
	_player3d.volume_db = base_volume_db
	add_child(_player3d)

	if clip_name != "" and AudioManager:
		var st := AudioManager.get_clip(clip_name)
		if st:
			_player3d.stream = st
			if looping_stream:
				_player3d.play()

	set_process(not looping_stream and trigger_interval > 0.0)

func set_emitter_active(enabled: bool, vol_db: float = base_volume_db) -> void:
	_active = enabled
	if _player3d == null:
		return
	_player3d.volume_db = vol_db
	if looping_stream:
		if enabled and not _player3d.playing and _player3d.stream:
			_player3d.play()
		elif not enabled and _player3d.playing:
			_player3d.stop()

func _process(delta: float) -> void:
	if not _active or _player3d == null or _player3d.stream == null:
		return
	_timer += delta
	if _timer >= trigger_interval:
		_timer = 0.0
		_player3d.play()
