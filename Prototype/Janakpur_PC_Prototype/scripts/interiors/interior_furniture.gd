extends Node3D
## Lightweight Interactive Interior Furniture & Prop Builder (Phase 25).

var furniture_id: String = ""
var display_name: String = "Object"
var interact_message: String = ""
var opens_shop_id: String = ""

func setup(f_id: String, d_name: String, msg: String, shop_id: String = "") -> void:
	furniture_id = f_id
	display_name = d_name
	interact_message = msg
	opens_shop_id = shop_id

func interact() -> Dictionary:
	return {"message": interact_message, "shop_id": opens_shop_id}

static func add_box(parent: Node3D, pos: Vector3, sz: Vector3, mat: Material, with_col: bool = true) -> Node3D:
	var root: Node3D
	if with_col:
		var sb := StaticBody3D.new()
		sb.collision_layer = 1
		sb.collision_mask = 0
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new()
		bs.size = sz
		cs.shape = bs
		sb.add_child(cs)
		root = sb
	else:
		root = Node3D.new()
	root.position = pos
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = sz
	mi.mesh = bm
	mi.material_override = mat
	root.add_child(mi)
	parent.add_child(root)
	return root
