extends Control
## Pause Menu (Escape to pause/resume) with Save, Load, Settings, and Main Menu.

@onready var main_panel: PanelContainer = $PausePanel
@onready var settings_menu: Control = $SettingsMenu
@onready var status_label: Label = $PausePanel/Margin/VBox/StatusLabel
@onready var slot_label: Label = $PausePanel/Margin/VBox/SlotInfoLabel

var is_paused: bool = false
var _map_mgr: Node3D = null
var _player: CharacterBody3D = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	settings_menu.visible = false
	_map_mgr = get_node_or_null("../../WorldMapManager")
	_player = get_node_or_null("../../Player")
	settings_menu.back_requested.connect(_on_settings_back)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if _map_mgr and _map_mgr.is_map_open:
			return # Let WorldMapManager close the map first
		var inv_ui := get_node_or_null("../InventoryUI")
		if inv_ui and inv_ui.is_open:
			return
		var shp_ui := get_node_or_null("../ShopUI")
		if shp_ui and shp_ui.is_open:
			return
		if not is_paused and _player and _player.active_dialogue_npc:
			return # Let player_controller close NPC dialogue first
		if settings_menu.visible:
			_on_settings_back()
		else:
			toggle_pause()
		get_viewport().set_input_as_handled()

func toggle_pause() -> void:
	if is_paused:
		resume_game()
	else:
		pause_game()

func pause_game() -> void:
	is_paused = true
	visible = true
	main_panel.visible = true
	settings_menu.visible = false
	status_label.text = ""
	_refresh_slot_info()
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func resume_game() -> void:
	is_paused = false
	visible = false
	settings_menu.visible = false
	get_tree().paused = false
	var args := OS.get_cmdline_user_args()
	var is_auto := false
	for a in args:
		if a.begins_with("--auto-"):
			is_auto = true
			break
	if not is_auto:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _refresh_slot_info() -> void:
	var meta := SaveManager.get_slot_metadata(1)
	if meta["valid"]:
		slot_label.text = "Slot 1: Score %d | Missions: %d | %s" % [meta["score"], meta["completed_count"], meta["timestamp"]]
	else:
		slot_label.text = "Slot 1: Empty"

func _on_resume_pressed() -> void:
	resume_game()

func _on_save_pressed() -> void:
	var world := get_tree().current_scene
	var ok := SaveManager.save_game(world, 1)
	status_label.text = "Game saved to Slot 1!" if ok else ("Save failed: " + SaveManager.last_error)
	_refresh_slot_info()

func _on_load_pressed() -> void:
	var world := get_tree().current_scene
	var ok := SaveManager.load_game_into_world(world, 1)
	status_label.text = "Game loaded from Slot 1!" if ok else ("Load failed: " + SaveManager.last_error)
	_refresh_slot_info()

func _on_settings_pressed() -> void:
	main_panel.visible = false
	settings_menu.sync_from_manager()
	settings_menu.visible = true

func _on_settings_back() -> void:
	settings_menu.visible = false
	main_panel.visible = true

func _on_main_menu_pressed() -> void:
	is_paused = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
