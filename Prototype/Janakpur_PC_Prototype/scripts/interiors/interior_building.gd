extends Node3D
## Builds the active lazy-loaded interior layout for Shops, Houses, and Janaki Mandir Hall.

const RoomBuilder := preload("res://scripts/interiors/interior_room.gd")
const FurnitureScript := preload("res://scripts/interiors/interior_furniture.gd")
const DoorScript := preload("res://scripts/interiors/interior_door.gd")
const JMats := preload("res://scripts/janakpur_materials.gd")

var interactables: Array[Node3D] = []
var exit_door: Node3D = null
var spawn_local_pos: Vector3 = Vector3(0, 1.0, 3.6)

func build_interior(b_id: String, b_name: String, b_type: String, shop_id: String = "") -> void:
	JMats.ensure_initialized()
	interactables.clear()

	if b_type == "SHOP":
		_build_shop_interior(b_id, b_name, shop_id)
	elif b_type == "HOUSE_A":
		_build_house_a(b_id, b_name)
	elif b_type == "HOUSE_B":
		_build_house_b(b_id, b_name)
	else:
		_build_landmark_hall(b_id, b_name)

func _add_light(pos: Vector3, energy: float = 1.6, rng: float = 18.0) -> void:
	var l := OmniLight3D.new()
	l.position = pos
	l.light_color = Color(1.0, 0.92, 0.78)
	l.light_energy = energy
	l.omni_range = rng
	l.shadow_enabled = false
	add_child(l)

func _add_exit_door(b_id: String, b_name: String, pos: Vector3) -> void:
	exit_door = DoorScript.new()
	exit_door.name = "ExitDoor"
	exit_door.position = pos
	add_child(exit_door)
	exit_door.setup(b_id, b_name, true)

func _add_furniture_node(f_id: String, d_name: String, pos: Vector3, msg: String, shop_id: String = "") -> Node3D:
	var f := FurnitureScript.new()
	f.name = f_id
	f.position = pos
	add_child(f)
	f.setup(f_id, d_name, msg, shop_id)
	interactables.append(f)
	return f

func _build_shop_interior(b_id: String, b_name: String, shop_id: String) -> void:
	# 14x12x3.8m Shop Floor + Back Storage Room (z < -2.5)
	var wall_mat := JMats.shop_wall_mats[0] if b_id == "grocery_01" else (JMats.shop_wall_mats[3] if b_id == "food_01" else (JMats.shop_wall_mats[2] if b_id == "drinks_01" else JMats.shop_wall_mats[4]))
	RoomBuilder.build_shell(self, Vector3(14, 3.8, 12), JMats.mat_plaza, wall_mat, JMats.mat_roof_concrete)
	RoomBuilder.add_partition_with_doorway(self, -2.5, 14.0, 3.8, 3.8, wall_mat)

	_add_light(Vector3(0, 3.3, 1.5), 1.8, 20.0)
	_add_light(Vector3(-2.5, 3.2, -4.2), 1.2, 12.0)
	spawn_local_pos = Vector3(0, 1.0, 2.8)
	_add_exit_door(b_id, b_name, Vector3(0, 0, 5.85))

	# Shop Counter (interactive -> opens ShopUI!)
	var ctr := _add_furniture_node("ShopCounter", "%s Counter" % b_name, Vector3(-1.5, 0, -0.4), "Opening %s..." % b_name, shop_id)
	FurnitureScript.add_box(ctr, Vector3(0, 0.55, 0), Vector3(4.2, 1.1, 0.9), JMats.mat_wood, true)

	# Display Shelves + Product Boxes
	var sh_l := _add_furniture_node("Shelves_L", "Product Shelves", Vector3(-5.6, 0, 1.5), "Browsing shelves inside %s." % b_name)
	FurnitureScript.add_box(sh_l, Vector3(0, 1.0, 0), Vector3(1.0, 2.0, 4.6), JMats.mat_wood, true)
	for bz in [-1.4, 0.0, 1.4]:
		FurnitureScript.add_box(sh_l, Vector3(0.1, 1.4, bz), Vector3(0.5, 0.4, 0.7), JMats.shop_awning_mats[int(absf(bz)) % 6], false)

	var sh_r := _add_furniture_node("Shelves_R", "Display Rack", Vector3(5.6, 0, 1.5), "Inspecting packaged goods.")
	FurnitureScript.add_box(sh_r, Vector3(0, 1.0, 0), Vector3(1.0, 2.0, 4.6), JMats.mat_wood, true)

	# Storage Crates in Back Room
	var st := _add_furniture_node("StorageCrates", "Storage Crates", Vector3(-4.2, 0, -4.4), "Stocked supply crates for the shop.")
	FurnitureScript.add_box(st, Vector3(0, 0.5, 0), Vector3(1.6, 1.0, 1.4), JMats.mat_wood, true)
	FurnitureScript.add_box(st, Vector3(1.8, 0.4, 0.1), Vector3(1.2, 0.8, 1.1), JMats.mat_janaki_cream, true)

	# Shopkeeper silhouette behind counter
	var sk := _add_furniture_node("Shopkeeper", "Shopkeeper", Vector3(-1.5, 0, -1.4), "Namaste! Step up to the counter to buy anything you need.", shop_id)
	FurnitureScript.add_box(sk, Vector3(0, 0.9, 0), Vector3(0.45, 1.4, 0.3), JMats.shop_sign_mats[2], true)
	FurnitureScript.add_box(sk, Vector3(0, 1.75, 0), Vector3(0.28, 0.28, 0.28), JMats.mat_janaki_cream, false)

func _build_house_a(b_id: String, b_name: String) -> void:
	# Layout A: Living Room (z > 0), Kitchen (x < 0, z < 0), Bedroom (x > 0, z < 0)
	RoomBuilder.build_shell(self, Vector3(14, 3.6, 12), JMats.mat_plaza, JMats.res_wall_mats[0], JMats.mat_roof_concrete)
	RoomBuilder.add_partition_with_doorway(self, 0.0, 14.0, 3.6, 0.0, JMats.res_wall_mats[0])
	RoomBuilder.add_partition_with_doorway(self, -3.0, 14.0, 3.6, -3.5, JMats.res_wall_mats[0]) # Kitchen/Bedroom divider

	_add_light(Vector3(0, 3.1, 2.8), 1.6, 18.0)
	_add_light(Vector3(0, 3.1, -3.2), 1.4, 16.0)
	spawn_local_pos = Vector3(0, 1.0, 2.8)
	_add_exit_door(b_id, b_name, Vector3(0, 0, 5.85))

	# Living Room: Table + Chairs + Mithila Art
	var tbl := _add_furniture_node("LivingTable", "Dining Table", Vector3(-3.2, 0, 2.5), "A wooden family dining table.")
	FurnitureScript.add_box(tbl, Vector3(0, 0.45, 0), Vector3(1.8, 0.9, 1.1), JMats.mat_wood, true)
	var chr := _add_furniture_node("LivingChair", "Wooden Chair", Vector3(-3.2, 0, 1.4), "You rest briefly on the chair.")
	FurnitureScript.add_box(chr, Vector3(0, 0.45, 0), Vector3(0.6, 0.9, 0.6), JMats.mat_wood, true)
	var art := _add_furniture_node("MithilaArt", "Mithila Wall Art", Vector3(6.8, 1.8, 2.5), "Colorful traditional Mithila-inspired geometric painting.")
	FurnitureScript.add_box(art, Vector3(0, 0, 0), Vector3(0.08, 1.2, 1.8), JMats.mat_mithila_band, false)

	# Kitchen (back left)
	var kitch := _add_furniture_node("KitchenCounter", "Kitchen Counter", Vector3(-4.5, 0, -4.8), "Clean kitchen counter with tea kettle and spices.")
	FurnitureScript.add_box(kitch, Vector3(0, 0.5, 0), Vector3(3.2, 1.0, 0.9), JMats.mat_janaki_cream, true)

	# Bedroom (back right)
	var bed := _add_furniture_node("BedroomBed", "Bed", Vector3(4.2, 0, -4.4), "A tidy bed with cotton sheets.")
	FurnitureScript.add_box(bed, Vector3(0, 0.35, 0), Vector3(2.0, 0.7, 2.4), JMats.shop_wall_mats[1], true)
	var cab := _add_furniture_node("BedroomCabinet", "Wardrobe Cabinet", Vector3(5.8, 0, -1.5), "Wooden storage cabinet.")
	FurnitureScript.add_box(cab, Vector3(0, 1.0, 0), Vector3(0.8, 2.0, 1.4), JMats.mat_wood, true)

func _build_house_b(b_id: String, b_name: String) -> void:
	# Layout B: Open Living/Kitchen + Side Bedroom
	RoomBuilder.build_shell(self, Vector3(13, 3.6, 12), JMats.mat_plaza, JMats.res_wall_mats[1], JMats.mat_roof_concrete)
	RoomBuilder.add_partition_with_doorway(self, -1.5, 13.0, 3.6, 3.2, JMats.res_wall_mats[1])

	_add_light(Vector3(0, 3.1, 2.5), 1.6, 18.0)
	_add_light(Vector3(0, 3.1, -3.5), 1.4, 16.0)
	spawn_local_pos = Vector3(0, 1.0, 2.8)
	_add_exit_door(b_id, b_name, Vector3(0, 0, 5.85))

	var sofa := _add_furniture_node("LivingSofa", "Living Room Sofa", Vector3(3.8, 0, 2.2), "Comfortable family sofa.")
	FurnitureScript.add_box(sofa, Vector3(0, 0.4, 0), Vector3(1.1, 0.8, 2.6), JMats.shop_awning_mats[2], true)
	var kitch := _add_furniture_node("KitchenStove", "Kitchen Counter", Vector3(-4.2, 0, 2.2), "Kitchen counter and utensils.")
	FurnitureScript.add_box(kitch, Vector3(0, 0.5, 0), Vector3(1.0, 1.0, 2.8), JMats.mat_janaki_cream, true)
	var bed := _add_furniture_node("MasterBed", "Bed", Vector3(-3.5, 0, -4.2), "Quiet bedroom with Mithila quilt.")
	FurnitureScript.add_box(bed, Vector3(0, 0.35, 0), Vector3(2.4, 0.7, 2.0), JMats.mat_mithila_band, true)

func _build_landmark_hall(b_id: String, b_name: String) -> void:
	RoomBuilder.build_shell(self, Vector3(20, 4.8, 16), JMats.mat_plaza, JMats.mat_janaki_white, JMats.mat_janaki_cream)
	_add_light(Vector3(0, 4.1, 0), 2.0, 26.0)
	spawn_local_pos = Vector3(0, 1.0, 4.6)
	_add_exit_door(b_id, b_name, Vector3(0, 0, 7.85))

	for px in [-6.0, 6.0]:
		for pz in [-4.0, 2.0]:
			FurnitureScript.add_box(self, Vector3(px, 2.4, pz), Vector3(0.8, 4.8, 0.8), JMats.mat_janaki_cream, true)

	var altar := _add_furniture_node("TempleAltar", "Janaki Mandir Inner Shrine", Vector3(0, 0, -5.2), "Peaceful inner sanctuary of Janaki Mandir.")
	FurnitureScript.add_box(altar, Vector3(0, 0.5, 0), Vector3(5.0, 1.0, 2.4), JMats.mat_gold, true)
	FurnitureScript.add_box(altar, Vector3(0, 1.2, -0.4), Vector3(3.6, 0.4, 0.4), JMats.mat_marigold, false)
