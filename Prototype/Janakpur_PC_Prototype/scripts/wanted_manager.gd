extends Node3D
## 5-Level Wanted System & Line-of-Sight Detection Manager (Phase 15).
## Levels 0..5: Clear -> Minor Investigation -> Search -> Pursuit -> Multi-Unit -> Citywide.

@export var max_detection_range: float = 55.0
@export var escape_cooldown_seconds: float = 8.0

var wanted_level: int = 0
var last_known_player_pos: Vector3 = Vector3.ZERO
var escape_timer: float = 0.0
var player_spotted_recently: bool = false

var _player: Node3D = null
var _sight_timer: float = 0.0
var _last_sight_check_ms: int = -1000

func _ready() -> void:
	_player = get_node_or_null("../Player")

func _process(delta: float) -> void:
	if wanted_level <= 0:
		escape_timer = 0.0
		player_spotted_recently = false
		return

	if _sight_timer > 0.0:
		_sight_timer -= delta
		player_spotted_recently = true
		escape_timer = 0.0
	else:
		player_spotted_recently = false
		escape_timer += delta
		if escape_timer >= escape_cooldown_seconds:
			escape_timer = 0.0
			wanted_level = maxi(0, wanted_level - 1)

func report_incident(pos: Vector3, severity: int = 1) -> void:
	wanted_level = clampi(wanted_level + severity, 1, 5)
	last_known_player_pos = pos
	escape_timer = 0.0
	_sight_timer = 2.0

func set_wanted_level(level: int) -> void:
	wanted_level = clampi(level, 0, 5)
	if wanted_level > 0 and _player:
		last_known_player_pos = _player.global_position
		_sight_timer = 2.0
	escape_timer = 0.0

func notify_police_sighting(pos: Vector3) -> void:
	last_known_player_pos = pos
	_sight_timer = 1.5
	escape_timer = 0.0
	_last_sight_check_ms = Time.get_ticks_msec()

func should_skip_redundant_los() -> bool:
	return player_spotted_recently and (Time.get_ticks_msec() - _last_sight_check_ms) < 120

func has_line_of_sight_to_player(observer_pos: Vector3) -> bool:
	if _player == null:
		return false
	var target_pos: Vector3 = _player.global_position + Vector3(0.0, 1.0, 0.0)
	var dist := observer_pos.distance_to(target_pos)
	if dist > max_detection_range:
		return false

	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(observer_pos, target_pos, 1) # World buildings only
	var hit := space.intersect_ray(query)
	return hit.is_empty()

func get_wanted_stars_string() -> String:
	if wanted_level == 0:
		return "NONE"
	var s := ""
	for i in wanted_level:
		s += "*"
	return "%s (%d/5)" % [s, wanted_level]
