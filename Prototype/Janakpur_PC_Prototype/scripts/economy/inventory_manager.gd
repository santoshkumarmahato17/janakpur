extends Node
## Persistent Player Inventory Manager (Phase 22 Autoload).
## Supports stack limits, slot limits, item usage, validation, and safe serialization.

signal inventory_changed()

const ItemDB := preload("res://scripts/economy/item_database.gd")
const ItemDataScript := preload("res://scripts/economy/item_data.gd")

@export var max_slots: int = 16

var _items: Dictionary = {} # item_id: String -> quantity: int

func _ready() -> void:
	ItemDB.ensure_initialized()

func reset_inventory() -> void:
	_items.clear()
	inventory_changed.emit()

func can_add_item(item_id: String, qty: int = 1) -> bool:
	if qty <= 0 or not ItemDB.has_item_def(item_id):
		return false
	var def = ItemDB.get_item(item_id)
	var cur: int = int(_items.get(item_id, 0))
	if cur == 0 and _items.size() >= max_slots:
		return false
	return (cur + qty) <= def.max_stack

func add_item(item_id: String, qty: int = 1) -> bool:
	if not can_add_item(item_id, qty):
		return false
	_items[item_id] = int(_items.get(item_id, 0)) + qty
	inventory_changed.emit()
	return true

func remove_item(item_id: String, qty: int = 1) -> bool:
	if qty <= 0 or not has_item(item_id, qty):
		return false
	var next_qty: int = int(_items[item_id]) - qty
	if next_qty <= 0:
		_items.erase(item_id)
	else:
		_items[item_id] = next_qty
	inventory_changed.emit()
	return true

func has_item(item_id: String, qty: int = 1) -> bool:
	if qty <= 0:
		return false
	return int(_items.get(item_id, 0)) >= qty

func get_quantity(item_id: String) -> int:
	return int(_items.get(item_id, 0))

func get_all_items() -> Dictionary:
	return _items.duplicate()

func use_item(item_id: String) -> Dictionary:
	if not has_item(item_id, 1):
		return {"ok": false, "message": "Item not in inventory."}
	var def = ItemDB.get_item(item_id)
	if def == null:
		return {"ok": false, "message": "Unknown item."}

	match def.category:
		ItemDataScript.ItemCategory.FOOD:
			remove_item(item_id, 1)
			return {"ok": true, "message": "Ate %s. Delicious!" % def.display_name}
		ItemDataScript.ItemCategory.DRINKS:
			remove_item(item_id, 1)
			return {"ok": true, "message": "Drank %s. Refreshing!" % def.display_name}
		ItemDataScript.ItemCategory.MISSION_ITEMS:
			return {"ok": false, "message": "%s is a mission item and cannot be consumed." % def.display_name}
		ItemDataScript.ItemCategory.UTILITY_ITEMS:
			return {"ok": true, "message": "Checked %s: ready for utility use." % def.display_name}
		ItemDataScript.ItemCategory.COLLECTIBLES:
			return {"ok": true, "message": "Inspected %s: %s" % [def.display_name, def.description]}
	return {"ok": false, "message": "Cannot use this item."}

func serialize() -> Array:
	var arr: Array = []
	for k: String in _items.keys():
		arr.append({"id": k, "qty": int(_items[k])})
	return arr

func deserialize(raw: Variant) -> void:
	_items.clear()
	if raw is Array:
		for entry in (raw as Array):
			if not (entry is Dictionary):
				continue
			var d := entry as Dictionary
			var id_str := String(d.get("id", ""))
			var qty := int(d.get("qty", 0))
			if id_str != "" and qty > 0 and ItemDB.has_item_def(id_str):
				var def = ItemDB.get_item(id_str)
				if _items.size() < max_slots or _items.has(id_str):
					_items[id_str] = mini(qty, def.max_stack)
	inventory_changed.emit()
