extends Control
## Lightweight Player Inventory Interface (I to toggle, Escape to close).

const ItemDB := preload("res://scripts/economy/item_database.gd")

@onready var balance_label: Label = $Panel/Margin/VBox/HeaderRow/BalanceLabel
@onready var item_list: ItemList = $Panel/Margin/VBox/ItemList
@onready var desc_label: Label = $Panel/Margin/VBox/DescLabel
@onready var feedback_label: Label = $Panel/Margin/VBox/FeedbackLabel
@onready var use_btn: Button = $Panel/Margin/VBox/BtnRow/UseBtn

var is_open: bool = false
var _item_ids: Array[String] = []
var _player: CharacterBody3D = null

func _ready() -> void:
	visible = false
	_player = get_node_or_null("../../Player")
	InventoryManager.inventory_changed.connect(refresh)
	CurrencyManager.balance_changed.connect(_on_balance_changed)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_I:
			if get_tree().paused:
				return
			toggle_inventory()
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_ESCAPE and is_open:
			close_inventory()
			get_viewport().set_input_as_handled()

func toggle_inventory() -> void:
	if is_open:
		close_inventory()
	else:
		open_inventory()

func open_inventory() -> void:
	if is_open or (_player and _player.in_vehicle):
		return
	is_open = true
	visible = true
	feedback_label.text = ""
	refresh()
	_set_player_controls(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func close_inventory() -> void:
	if not is_open:
		return
	is_open = false
	visible = false
	_set_player_controls(true)
	var args := OS.get_cmdline_user_args()
	var is_auto := false
	for a in args:
		if a.begins_with("--auto-"):
			is_auto = true
			break
	if not is_auto:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _set_player_controls(enabled: bool) -> void:
	if _player == null:
		return
	_player.set_physics_process(enabled)
	_player.set_process_unhandled_input(enabled)
	if _player.camera_rig:
		_player.camera_rig.set_physics_process(enabled)
		_player.camera_rig.set_process_unhandled_input(enabled)

func _on_balance_changed(_bal: int) -> void:
	if balance_label:
		balance_label.text = CurrencyManager.get_formatted_balance()

func refresh() -> void:
	if not visible:
		return
	balance_label.text = CurrencyManager.get_formatted_balance()
	item_list.clear()
	_item_ids.clear()
	var all_items := InventoryManager.get_all_items()
	for id_str: String in all_items.keys():
		var def = ItemDB.get_item(id_str)
		if def == null:
			continue
		var qty: int = int(all_items[id_str])
		_item_ids.append(id_str)
		item_list.add_item("%s [%s]  x%d" % [def.display_name, def.get_category_name(), qty])

	if _item_ids.is_empty():
		desc_label.text = "Inventory is empty. Visit shops along Main Avenue!"
		use_btn.disabled = true
	else:
		item_list.select(0)
		_on_item_selected(0)

func _on_item_selected(idx: int) -> void:
	if idx < 0 or idx >= _item_ids.size():
		return
	var def = ItemDB.get_item(_item_ids[idx])
	if def:
		desc_label.text = "%s — %s" % [def.get_category_name(), def.description]
		use_btn.disabled = not def.usable

func _on_use_pressed() -> void:
	var sel := item_list.get_selected_items()
	if sel.is_empty():
		return
	var idx: int = sel[0]
	if idx < 0 or idx >= _item_ids.size():
		return
	var res := InventoryManager.use_item(_item_ids[idx])
	feedback_label.text = String(res["message"])
	var am := get_node_or_null("/root/AudioManager")
	if am and res["ok"]:
		am.play_sfx_2d("ui_click", -10.0)
	refresh()

func _on_close_pressed() -> void:
	close_inventory()
