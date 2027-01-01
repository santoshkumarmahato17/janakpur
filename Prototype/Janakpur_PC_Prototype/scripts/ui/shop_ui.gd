extends Control
## Interactive Local Shop Interface (E near shop to open, Escape/Close to exit).

const ItemDB := preload("res://scripts/economy/item_database.gd")

@onready var title_label: Label = $Panel/Margin/VBox/HeaderRow/TitleLabel
@onready var balance_label: Label = $Panel/Margin/VBox/HeaderRow/BalanceLabel
@onready var item_list: ItemList = $Panel/Margin/VBox/ItemList
@onready var desc_label: Label = $Panel/Margin/VBox/DescLabel
@onready var qty_spin: SpinBox = $Panel/Margin/VBox/ActionRow/QtySpin
@onready var buy_btn: Button = $Panel/Margin/VBox/ActionRow/BuyBtn
@onready var feedback_label: Label = $Panel/Margin/VBox/FeedbackLabel

var is_open: bool = false
var _current_shop: Dictionary = {}
var _stock_ids: Array[String] = []
var _shop_mgr: Node3D = null
var _player: CharacterBody3D = null

func _ready() -> void:
	visible = false
	_shop_mgr = get_node_or_null("../../ShopManager")
	_player = get_node_or_null("../../Player")

func _unhandled_input(event: InputEvent) -> void:
	if is_open and event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		close_shop()
		get_viewport().set_input_as_handled()

func open_shop(shop_data: Dictionary) -> void:
	if shop_data.is_empty():
		return
	_current_shop = shop_data
	is_open = true
	visible = true
	title_label.text = String(shop_data["name"]).to_upper()
	balance_label.text = CurrencyManager.get_formatted_balance()
	feedback_label.text = ""
	qty_spin.value = 1

	item_list.clear()
	_stock_ids.clear()
	for id_str: String in shop_data["items"]:
		var def = ItemDB.get_item(id_str)
		if def == null:
			continue
		_stock_ids.append(id_str)
		item_list.add_item("%s — Rs. %d" % [def.display_name, def.price])

	if _stock_ids.size() > 0:
		item_list.select(0)
		_on_item_selected(0)
	_set_player_controls(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func close_shop() -> void:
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

func _on_item_selected(idx: int) -> void:
	if idx < 0 or idx >= _stock_ids.size():
		return
	var def = ItemDB.get_item(_stock_ids[idx])
	if def:
		desc_label.text = "%s (%s, Max Stack: %d)" % [def.description, def.get_category_name(), def.max_stack]

func _on_buy_pressed() -> void:
	if _shop_mgr == null or _current_shop.is_empty():
		return
	var sel := item_list.get_selected_items()
	if sel.is_empty():
		return
	var idx: int = sel[0]
	var item_id := _stock_ids[idx]
	var qty := int(qty_spin.value)
	var res: Dictionary = _shop_mgr.purchase_item(String(_current_shop["id"]), item_id, qty)
	feedback_label.text = String(res["message"])
	balance_label.text = CurrencyManager.get_formatted_balance()
	var am := get_node_or_null("/root/AudioManager")
	if am and res["ok"]:
		am.play_sfx_2d("ui_click", -10.0)

func _on_close_pressed() -> void:
	close_shop()
