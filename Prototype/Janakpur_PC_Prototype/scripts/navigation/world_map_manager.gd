extends Node3D
## Manages opening/closing the full-screen Janakpur World Map (M / Esc)
## and pausing player/vehicle movement controls while the map is open.

signal map_toggled(is_open: bool)

var is_map_open: bool = false

var _world_map_ui: Control = null
var _player: CharacterBody3D = null
var _nav_mgr: Node3D = null
var _mission_mgr: Node3D = null
var _prev_mouse_mode: int = Input.MOUSE_MODE_CAPTURED

func _ready() -> void:
	_player = get_node_or_null("../Player")
	_nav_mgr = get_node_or_null("../NavigationManager")
	_mission_mgr = get_node_or_null("../MissionManager")
	_world_map_ui = get_node_or_null("../BenchmarkHUD/WorldMap")
	if _world_map_ui and _world_map_ui.has_method("bind_managers"):
		_world_map_ui.bind_managers(self, _nav_mgr, _mission_mgr)
		_world_map_ui.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_M:
			toggle_map()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ESCAPE and is_map_open:
			close_map()
			get_viewport().set_input_as_handled()

func toggle_map() -> void:
	if is_map_open:
		close_map()
	else:
		open_map()

func open_map() -> void:
	if is_map_open:
		return
	is_map_open = true
	_prev_mouse_mode = Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_set_gameplay_controls_enabled(false)
	if _world_map_ui:
		_world_map_ui.open_view()
	map_toggled.emit(true)

func close_map() -> void:
	if not is_map_open:
		return
	is_map_open = false
	if _world_map_ui:
		_world_map_ui.close_view()
	_set_gameplay_controls_enabled(true)
	var args := OS.get_cmdline_user_args()
	var is_auto := false
	for a in args:
		if a.begins_with("--auto-"):
			is_auto = true
			break
	if not is_auto:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	map_toggled.emit(false)

func _set_gameplay_controls_enabled(enabled: bool) -> void:
	if _player == null:
		return
	if _player.in_vehicle and _player.current_vehicle and is_instance_valid(_player.current_vehicle):
		var v: Node = _player.current_vehicle
		v.set_physics_process(enabled)
		if v.has_node("CameraPivot"):
			var cam_rig := v.get_node("CameraPivot")
			cam_rig.set_physics_process(enabled)
			cam_rig.set_process_unhandled_input(enabled)
	else:
		_player.set_physics_process(enabled)
		if _player.camera_rig:
			_player.camera_rig.set_physics_process(enabled)
			_player.camera_rig.set_process_unhandled_input(enabled)
	_player.set_process_unhandled_input(enabled)
