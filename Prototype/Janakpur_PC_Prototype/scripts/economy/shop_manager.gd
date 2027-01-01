extends Node3D
## Interactive Janakpur Street Shop Manager (Phase 22).
## Places 4 shops at existing MarketBuildings storefronts along Main Avenue.

const ItemDB := preload("res://scripts/economy/item_database.gd")

var shops: Array[Dictionary] = []

func _ready() -> void:
	ItemDB.ensure_initialized()
	_register_shops()
	_create_shop_markers()

func _register_shops() -> void:
	shops = [
		{
			"id": "grocery_01",
			"name": "Mithila General Grocery",
			"pos": Vector3(-42.0, 0.2, 13.5),
			"items": ["samosa", "mithai_box", "bottled_water", "mithila_souvenir"]
		},
		{
			"id": "food_01",
			"name": "Janakpur Chaat & Snacks",
			"pos": Vector3(36.0, 0.2, -13.5),
			"items": ["samosa", "chana_chat", "mithai_box"]
		},
		{
			"id": "drinks_01",
			"name": "Maithili Tea & Lassi Corner",
			"pos": Vector3(-102.0, 0.2, 13.5),
			"items": ["masala_tea", "lassi", "bottled_water"]
		},
		{
			"id": "utility_01",
			"name": "Bazaar Utility & Hardware",
			"pos": Vector3(96.0, 0.2, -13.5),
			"items": ["torch", "repair_kit", "mithila_souvenir"]
		}
	]

func _create_shop_markers() -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.22, 0.85, 0.45)
	mat.emission_enabled = true
	mat.emission = Color(0.20, 0.85, 0.45)
	mat.emission_energy_multiplier = 0.7

	var cyl := CylinderMesh.new()
	cyl.top_radius = 0.95
	cyl.bottom_radius = 1.05
	cyl.height = 0.05
	cyl.radial_segments = 14

	for sh: Dictionary in shops:
		var mi := MeshInstance3D.new()
		mi.name = "ShopMarker_" + String(sh["id"])
		mi.mesh = cyl
		mi.material_override = mat
		mi.position = (sh["pos"] as Vector3) + Vector3(0, -0.05, 0)
		mi.visibility_range_end = 90.0
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)

func get_shop(shop_id: String) -> Dictionary:
	for sh: Dictionary in shops:
		if String(sh["id"]) == shop_id:
			return sh
	return {}

func find_nearest_shop(pos: Vector3, max_dist: float = 3.2) -> Dictionary:
	var best: Dictionary = {}
	var best_d := max_dist
	for sh: Dictionary in shops:
		var d := pos.distance_to(sh["pos"] as Vector3)
		if d < best_d:
			best_d = d
			best = sh
	return best

func purchase_item(shop_id: String, item_id: String, qty: int) -> Dictionary:
	if qty <= 0:
		return {"ok": false, "message": "Invalid quantity."}
	var sh := get_shop(shop_id)
	if sh.is_empty():
		return {"ok": false, "message": "Shop not found."}
	var stock: Array = sh["items"]
	if not (item_id in stock):
		return {"ok": false, "message": "Item unavailable at this shop."}

	var def = ItemDB.get_item(item_id)
	if def == null:
		return {"ok": false, "message": "Unknown item."}

	var total_cost: int = def.price * qty
	if not CurrencyManager.can_afford(total_cost):
		return {"ok": false, "message": "Insufficient funds (need Rs. %d)." % total_cost}

	if not InventoryManager.can_add_item(item_id, qty):
		return {"ok": false, "message": "Inventory full or max stack (%d) reached." % def.max_stack}

	if not CurrencyManager.spend_currency(total_cost):
		return {"ok": false, "message": "Transaction failed."}

	InventoryManager.add_item(item_id, qty)
	return {"ok": true, "message": "Purchased %dx %s for Rs. %d." % [qty, def.display_name, total_cost]}
