extends RefCounted
## Static Item Registry for Janakpur Open World (Phase 22).
## Prevents duplicate item IDs and provides lookup across shops, inventory, and missions.

const ItemDataScript := preload("res://scripts/economy/item_data.gd")

static var _initialized: bool = false
static var _items: Dictionary = {} # String -> ItemDataScript

static func ensure_initialized() -> void:
	if _initialized:
		return
	_initialized = true
	_register("samosa", "Janakpur Samosa", "Crisp spiced potato pastry from the market stall.", ItemDataScript.ItemCategory.FOOD, 10, 30, true)
	_register("mithai_box", "Mithila Sweets Box", "Traditional festive sweets packed for sharing.", ItemDataScript.ItemCategory.FOOD, 5, 80, true)
	_register("chana_chat", "Spiced Chana Chat", "Tangy street-style chickpea snack.", ItemDataScript.ItemCategory.FOOD, 10, 45, true)
	_register("masala_tea", "Hot Masala Tea", "Warm spiced tea served in a clay cup.", ItemDataScript.ItemCategory.DRINKS, 10, 20, true)
	_register("lassi", "Sweet Mango Lassi", "Chilled yogurt drink popular in warm weather.", ItemDataScript.ItemCategory.DRINKS, 8, 50, true)
	_register("bottled_water", "Mineral Water", "Refreshing sealed drinking water.", ItemDataScript.ItemCategory.DRINKS, 12, 25, true)
	_register("deepak_parcel", "Deepak's Parcel", "Important wrapped package for Kavita on Residential Street.", ItemDataScript.ItemCategory.MISSION_ITEMS, 1, 0, false)
	_register("torch", "Pocket Flashlight", "Compact utility light for dark streets.", ItemDataScript.ItemCategory.UTILITY_ITEMS, 2, 150, true)
	_register("repair_kit", "Basic Tool Kit", "Handy wrench and patch kit stored for future use.", ItemDataScript.ItemCategory.UTILITY_ITEMS, 2, 250, true)
	_register("mithila_souvenir", "Mithila Folk Souvenir", "Hand-painted cultural keepsake from Janakpur.", ItemDataScript.ItemCategory.COLLECTIBLES, 3, 180, true)

static func _register(id_str: String, d_name: String, desc: String, cat: int, stack_lim: int, cost: int, can_use: bool) -> bool:
	if id_str == "" or _items.has(id_str):
		return false
	_items[id_str] = ItemDataScript.new(id_str, d_name, desc, cat, stack_lim, cost, can_use)
	return true

static func get_item(item_id: String):
	ensure_initialized()
	return _items.get(item_id, null)

static func has_item_def(item_id: String) -> bool:
	ensure_initialized()
	return _items.has(item_id)
