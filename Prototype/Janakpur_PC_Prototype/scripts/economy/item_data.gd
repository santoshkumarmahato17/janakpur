extends RefCounted
## Reusable Item Definition for Janakpur Open World (Phase 22).

enum ItemCategory {
	FOOD,
	DRINKS,
	MISSION_ITEMS,
	UTILITY_ITEMS,
	COLLECTIBLES
}

var item_id: String = ""
var display_name: String = ""
var description: String = ""
var category: ItemCategory = ItemCategory.FOOD
var max_stack: int = 10
var price: int = 20
var usable: bool = true

func _init(
		id_str: String = "",
		d_name: String = "",
		desc: String = "",
		cat: ItemCategory = ItemCategory.FOOD,
		stack_lim: int = 10,
		cost: int = 20,
		can_use: bool = true
	) -> void:
	item_id = id_str
	display_name = d_name
	description = desc
	category = cat
	max_stack = maxi(1, stack_lim)
	price = maxi(0, cost)
	usable = can_use

func get_category_name() -> String:
	match category:
		ItemCategory.FOOD: return "Food"
		ItemCategory.DRINKS: return "Drinks"
		ItemCategory.MISSION_ITEMS: return "Mission Items"
		ItemCategory.UTILITY_ITEMS: return "Utility Items"
		ItemCategory.COLLECTIBLES: return "Collectibles"
	return "Other"
