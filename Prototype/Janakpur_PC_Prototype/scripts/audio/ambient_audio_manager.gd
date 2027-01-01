extends Node3D
## Spatial Landmark & Day/Night Environmental Ambience Manager (Phase 20).

const SpatialEmitter := preload("res://scripts/audio/spatial_sound_emitter.gd")

var _dn_mgr: Node3D = null
var _bell_emitter: Node3D = null
var _market_emitter: Node3D = null
var _check_timer: float = 0.0
var _last_night: bool = false

func _ready() -> void:
	_dn_mgr = get_node_or_null("../DayNightManager")
	_spawn_ambient_emitters()
	_update_day_night_ambience(true)

func _spawn_ambient_emitters() -> void:
	_bell_emitter = _add_emitter("JanakiTempleBell", Vector3(-179, 8, -100), "temple_bell", false, 90.0, -10.0, 18.0)
	_market_emitter = _add_emitter("MarketAmbience", Vector3(-35, 2, 0), "market_ambience", true, 85.0, -15.0, 0.0)
	_add_emitter("DhanushSagarAmbience", Vector3(80, 2, 155), "outdoor_clear", true, 90.0, -20.0, 0.0)
	_add_emitter("GangaSagarAmbience", Vector3(268, 2, 133), "outdoor_clear", true, 95.0, -20.0, 0.0)

func _add_emitter(e_name: String, pos: Vector3, clip: String, loop: bool, max_d: float, vol_db: float, interval: float) -> Node3D:
	var em := SpatialEmitter.new()
	em.name = e_name
	em.position = pos
	em.clip_name = clip
	em.looping_stream = loop
	em.max_distance = max_d
	em.base_volume_db = vol_db
	em.trigger_interval = interval
	add_child(em)
	return em

func _process(delta: float) -> void:
	_check_timer += delta
	if _check_timer < 1.0:
		return
	_check_timer = 0.0
	_update_day_night_ambience(false)

func _update_day_night_ambience(force: bool) -> void:
	var is_night: bool = (_dn_mgr != null and _dn_mgr.are_streetlights_on())
	if not force and is_night == _last_night:
		return
	_last_night = is_night
	if _market_emitter:
		_market_emitter.set_emitter_active(true, -26.0 if is_night else -15.0)
	if _bell_emitter:
		_bell_emitter.set_emitter_active(not is_night, -10.0)
