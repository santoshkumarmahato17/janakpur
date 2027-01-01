extends Control
## Original Main Menu for JANAKPUR OPEN WORLD (Phase 19).
## Automatically forwards --auto-* test flags to main_test.tscn so all regression suites work directly.

@onready var menu_panel: PanelContainer = $MenuPanel
@onready var continue_btn: Button = $MenuPanel/Margin/VBox/ContinueBtn
@onready var load_btn: Button = $MenuPanel/Margin/VBox/LoadBtn
@onready var slot_label: Label = $MenuPanel/Margin/VBox/SlotLabel
@onready var settings_menu: Control = $SettingsMenu

func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	settings_menu.visible = false
	settings_menu.back_requested.connect(_on_settings_back)

	var args := OS.get_cmdline_user_args()
	for a in args:
		if a.begins_with("--auto-") and a != "--auto-phase19-menu-test":
			call_deferred("_forward_to_world")
			return

	_refresh_save_buttons()
	if "--auto-phase19-menu-test" in args:
		call_deferred("_run_menu_test")
		return
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_music("menu_ambience", -18.0)

func _forward_to_world() -> void:
	get_tree().change_scene_to_file("res://scenes/main_test.tscn")

func _refresh_save_buttons() -> void:
	var meta := SaveManager.get_slot_metadata(1)
	var valid := bool(meta["valid"])
	continue_btn.disabled = not valid
	load_btn.disabled = not valid
	if valid:
		slot_label.text = "Slot 1: Score %d | Missions: %d | %s" % [meta["score"], meta["completed_count"], meta["timestamp"]]
	else:
		slot_label.text = "No saved game found in Slot 1."

func _on_new_game_pressed() -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.stop_music()
		am.play_sfx_2d("ui_start", -10.0)
	SaveManager.start_new_game()

func _on_continue_pressed() -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.stop_music()
		am.play_sfx_2d("ui_start", -10.0)
	if not SaveManager.continue_game(1):
		slot_label.text = "Failed to load save: " + SaveManager.last_error

func _on_load_pressed() -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.stop_music()
		am.play_sfx_2d("ui_start", -10.0)
	if not SaveManager.continue_game(1):
		slot_label.text = "Failed to load save: " + SaveManager.last_error

func _on_settings_pressed() -> void:
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx_2d("ui_click", -10.0)
	menu_panel.visible = false
	settings_menu.sync_from_manager()
	settings_menu.visible = true

func _on_settings_back() -> void:
	settings_menu.visible = false
	menu_panel.visible = true

func _on_exit_pressed() -> void:
	get_tree().quit(0)

func _run_menu_test() -> void:
	print("PHASE19_MENU_TEST_START")
	var valid := SaveManager.has_valid_save(1)
	print("P19_MENU_SAVE_EXISTS: %s" % str(valid))
	print("P19_MENU_CONTINUE_ENABLED: %s" % str(not continue_btn.disabled))
	print("PHASE19_MENU_TEST_END")
	get_tree().quit(0)
