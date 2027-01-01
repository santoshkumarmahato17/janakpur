extends RefCounted
## Procedural humanoid NPC & Janakpur clothing builder (Phase 14).
## Builds detailed, properly grounded humanoids (feet at y=0) with 6 clothing styles,
## hair variations, Mithila Paag / cultural trim, and rain umbrellas using shared materials.

const JMats := preload("res://scripts/janakpur_materials.gd")

enum ClothingStyle {
	CASUAL_SHIRT,
	KURTA_PAJAMA,
	SAREE,
	SALWAR_SUIT,
	SHOPKEEPER,
	FESTIVE_MITHILA,
	POLICE_OFFICER
}

static var _mats_ready: bool = false
static var mat_hair_black: StandardMaterial3D
static var mat_hair_brown: StandardMaterial3D
static var mat_shoe: StandardMaterial3D
static var mat_saree_border: StandardMaterial3D
static var mat_apron: StandardMaterial3D
static var mat_umbrella: StandardMaterial3D
static var mat_eye_white: StandardMaterial3D
static var mat_eye_iris: StandardMaterial3D
static var mat_lip: StandardMaterial3D
static var mat_sole: StandardMaterial3D
static var skin_mats: Array[StandardMaterial3D] = []
static var _mesh_cache: Dictionary = {}

static func ensure_materials() -> void:
	if _mats_ready:
		return
	_mats_ready = true
	JMats.ensure_initialized()

	mat_hair_black = _make_mat(Color(0.08, 0.07, 0.07), 0.85)
	mat_hair_brown = _make_mat(Color(0.22, 0.15, 0.10), 0.85)
	mat_shoe = _make_mat(Color(0.14, 0.12, 0.11), 0.78)
	mat_saree_border = _make_mat(Color(0.86, 0.64, 0.16), 0.55)
	mat_apron = _make_mat(Color(0.88, 0.86, 0.80), 0.88)
	mat_umbrella = _make_mat(Color(0.14, 0.24, 0.44), 0.65)
	mat_eye_white = _make_mat(Color(0.95, 0.95, 0.96), 0.35)
	mat_eye_iris = _make_mat(Color(0.10, 0.08, 0.07), 0.25)
	mat_lip = _make_mat(Color(0.58, 0.34, 0.30), 0.72)
	mat_sole = _make_mat(Color(0.08, 0.08, 0.09), 0.92)

	for sc: Color in [
		Color(0.68, 0.50, 0.37),
		Color(0.60, 0.43, 0.31),
		Color(0.75, 0.57, 0.44)
	]:
		skin_mats.append(_make_mat(sc, 0.75))

static func _make_mat(col: Color, rough: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = rough
	return m

static func populate_humanoid(
		visual_root: Node3D,
		style: ClothingStyle,
		hair_variant: int,
		skin_idx: int,
		top_mat: Material,
		bottom_mat: Material,
		has_paag: bool,
		has_umbrella_prop: bool
	) -> Dictionary:
	ensure_materials()
	for c in visual_root.get_children():
		c.queue_free()

	var skin_mat := skin_mats[skin_idx % skin_mats.size()]
	var hair_mat := mat_hair_black if (hair_variant % 3 != 2) else mat_hair_brown

	# Shoulder width slight variation by clothing/build
	var torso_w := 0.38 if (style == ClothingStyle.SAREE or style == ClothingStyle.SALWAR_SUIT) else 0.42
	var arm_x := torso_w * 0.5 + 0.065

	# 1. Torso & Clothing Layers
	var torso_node := Node3D.new()
	torso_node.name = "TorsoGroup"
	torso_node.position = Vector3(0, 1.06, 0)
	visual_root.add_child(torso_node)

	_add_cyl(torso_node, "TorsoMesh", Vector3.ZERO, torso_w * 0.48, 0.56, top_mat, Vector3(1.0, 1.0, 0.62))
	_add_box(torso_node, "Collar", Vector3(0, 0.27, -0.02), Vector3(0.17, 0.045, 0.14), top_mat, 45.0)
	if style == ClothingStyle.CASUAL_SHIRT:
		_add_box(torso_node, "WaistBelt", Vector3(0, -0.25, 0), Vector3(torso_w * 0.96, 0.055, 0.24), mat_shoe, 45.0)
		_add_box(torso_node, "BeltBuckle", Vector3(0, -0.25, -0.125), Vector3(0.055, 0.045, 0.02), mat_saree_border, 40.0)

	if style == ClothingStyle.KURTA_PAJAMA or style == ClothingStyle.SALWAR_SUIT or style == ClothingStyle.FESTIVE_MITHILA:
		# Knee-length tunic skirt
		_add_cyl(torso_node, "TunicSkirt", Vector3(0, -0.34, 0), torso_w * 0.50, 0.28, top_mat, Vector3(1.0, 1.0, 0.68))
		if style == ClothingStyle.FESTIVE_MITHILA:
			_add_box(torso_node, "MithilaTrim", Vector3(0, -0.45, 0), Vector3(torso_w * 0.96, 0.06, 0.26), JMats.mat_mithila_band)
		if style == ClothingStyle.SALWAR_SUIT:
			# Dupatta shoulder scarf
			var dup := _add_box(torso_node, "Dupatta", Vector3(-0.08, 0.04, 0), Vector3(0.14, 0.54, 0.25), mat_saree_border)
			dup.rotation.z = deg_to_rad(18.0)
	elif style == ClothingStyle.SAREE:
		# Draped saree lower skirt + pallu sash + gold border
		_add_cyl(visual_root, "SareeSkirt", Vector3(0, 0.44, 0), 0.19, 0.74, bottom_mat, Vector3(1.05, 1.0, 0.85))
		_add_cyl(visual_root, "SareeHem", Vector3(0, 0.10, 0), 0.195, 0.06, mat_saree_border, Vector3(1.05, 1.0, 0.85))
		var pallu := _add_box(torso_node, "SareePallu", Vector3(0.05, 0.02, 0), Vector3(0.16, 0.56, 0.25), bottom_mat)
		pallu.rotation.z = deg_to_rad(-22.0)
	elif style == ClothingStyle.SHOPKEEPER:
		_add_box(torso_node, "ShopApron", Vector3(0, -0.08, -0.115), Vector3(0.30, 0.46, 0.03), mat_apron)
	elif style == ClothingStyle.POLICE_OFFICER:
		# Utility belt + gold buckle + shoulder badge tabs
		_add_box(torso_node, "UtilityBelt", Vector3(0, -0.24, 0), Vector3(torso_w * 1.02, 0.07, 0.25), mat_shoe)
		_add_box(torso_node, "BeltBuckle", Vector3(0, -0.24, -0.128), Vector3(0.08, 0.06, 0.02), mat_saree_border)
		_add_box(torso_node, "ChestBadge", Vector3(-0.10, 0.12, -0.12), Vector3(0.06, 0.07, 0.02), mat_saree_border)

	# 2. Neck & HeadPivot (for looking around animation)
	_add_cyl(visual_root, "Neck", Vector3(0, 1.37, 0), 0.058, 0.10, skin_mat)

	var head_pivot := Node3D.new()
	head_pivot.name = "HeadPivot"
	head_pivot.position = Vector3(0, 1.48, 0)
	visual_root.add_child(head_pivot)

	_add_sphere(head_pivot, "HeadMesh", Vector3(0, 0.04, 0), 0.12, 0.25, skin_mat)
	# Facial features & Ears (LOD culled beyond 42m for performance)
	for sx: float in [-1.0, 1.0]:
		_add_box(head_pivot, "Ear_%d" % int(sx), Vector3(sx * 0.118, 0.035, 0.005), Vector3(0.024, 0.052, 0.036), skin_mat, 42.0)
		_add_box(head_pivot, "EyeW_%d" % int(sx), Vector3(sx * 0.042, 0.058, -0.108), Vector3(0.028, 0.016, 0.014), mat_eye_white, 42.0)
		_add_box(head_pivot, "EyeI_%d" % int(sx), Vector3(sx * 0.042, 0.058, -0.113), Vector3(0.013, 0.014, 0.010), mat_eye_iris, 42.0)
		_add_box(head_pivot, "Brow_%d" % int(sx), Vector3(sx * 0.042, 0.078, -0.108), Vector3(0.034, 0.009, 0.014), hair_mat, 42.0)
	_add_box(head_pivot, "Nose", Vector3(0, 0.032, -0.116), Vector3(0.022, 0.036, 0.024), skin_mat, 42.0)
	_add_box(head_pivot, "Mouth", Vector3(0, -0.008, -0.109), Vector3(0.040, 0.010, 0.012), mat_lip, 42.0)

	# Hair styles, Mithila Paag, or Police Cap
	if style == ClothingStyle.POLICE_OFFICER:
		_add_cyl(head_pivot, "PoliceCapCrown", Vector3(0, 0.14, 0), 0.132, 0.08, bottom_mat)
		_add_box(head_pivot, "PoliceCapVisor", Vector3(0, 0.10, -0.12), Vector3(0.18, 0.025, 0.10), mat_shoe)
		_add_box(head_pivot, "PoliceCapBadge", Vector3(0, 0.15, -0.13), Vector3(0.05, 0.04, 0.02), mat_saree_border)
	elif has_paag:
		_add_cyl(head_pivot, "MithilaPaagBase", Vector3(0, 0.13, 0.01), 0.135, 0.11, JMats.mat_mithila_band)
		_add_box(head_pivot, "MithilaPaagCrest", Vector3(0, 0.19, -0.02), Vector3(0.16, 0.05, 0.14), JMats.mat_marigold)
	else:
		_add_sphere(head_pivot, "HairCap", Vector3(0, 0.08, 0.015), 0.126, 0.20, hair_mat)
		_add_box(head_pivot, "HairFringe", Vector3(0, 0.115, -0.088), Vector3(0.15, 0.035, 0.05), hair_mat, 45.0)
		var h_type := hair_variant % 4
		if h_type == 1: # Bun updo
			_add_sphere(head_pivot, "HairBun", Vector3(0, 0.07, 0.14), 0.065, 0.12, hair_mat)
		elif h_type == 2: # Long back hair
			_add_box(head_pivot, "HairBack", Vector3(0, -0.04, 0.11), Vector3(0.19, 0.26, 0.07), hair_mat)
		elif h_type == 3: # Side-parted hair
			_add_box(head_pivot, "HairSide", Vector3(-0.07, 0.08, -0.04), Vector3(0.07, 0.06, 0.12), hair_mat, 45.0)

	# 3. Left & Right Arm Pivots (Sleeve + Forearm + Hand)
	var l_arm := Node3D.new()
	l_arm.name = "LeftArmPivot"
	l_arm.position = Vector3(-arm_x, 1.30, 0)
	visual_root.add_child(l_arm)
	_build_arm(l_arm, top_mat, skin_mat)

	var r_arm := Node3D.new()
	r_arm.name = "RightArmPivot"
	r_arm.position = Vector3(arm_x, 1.30, 0)
	visual_root.add_child(r_arm)
	_build_arm(r_arm, top_mat, skin_mat)

	# Optional Rain Umbrella attached to RightArmPivot (hidden until rain starts)
	var umbrella_root: Node3D = null
	if has_umbrella_prop:
		umbrella_root = Node3D.new()
		umbrella_root.name = "UmbrellaRoot"
		umbrella_root.position = Vector3(0.06, -0.25, -0.18)
		umbrella_root.visible = false
		r_arm.add_child(umbrella_root)
		_add_cyl(umbrella_root, "Shaft", Vector3(0, 0.35, 0), 0.014, 0.72, mat_shoe)
		var canopy := _add_cyl(umbrella_root, "Canopy", Vector3(0, 0.70, 0), 0.46, 0.14, mat_umbrella)
		(canopy.mesh as CylinderMesh).top_radius = 0.04

	# 4. Left & Right Leg Pivots (Grounded: foot bottom exactly at y = 0.0)
	var l_leg := Node3D.new()
	l_leg.name = "LeftLegPivot"
	l_leg.position = Vector3(-0.105, 0.78, 0)
	visual_root.add_child(l_leg)
	_build_leg(l_leg, bottom_mat, style == ClothingStyle.SAREE)

	var r_leg := Node3D.new()
	r_leg.name = "RightLegPivot"
	r_leg.position = Vector3(0.105, 0.78, 0)
	visual_root.add_child(r_leg)
	_build_leg(r_leg, bottom_mat, style == ClothingStyle.SAREE)

	return {
		"torso": torso_node,
		"head_pivot": head_pivot,
		"left_arm": l_arm,
		"right_arm": r_arm,
		"left_leg": l_leg,
		"right_leg": r_leg,
		"umbrella": umbrella_root
	}

static func _build_arm(pivot: Node3D, sleeve_mat: Material, skin_mat: Material) -> void:
	_add_cyl(pivot, "UpperSleeve", Vector3(0, -0.14, 0), 0.056, 0.26, sleeve_mat)
	_add_cyl(pivot, "Forearm", Vector3(0, -0.36, 0), 0.044, 0.22, skin_mat)
	_add_box(pivot, "Palm", Vector3(0, -0.49, 0), Vector3(0.046, 0.07, 0.065), skin_mat, 45.0)
	_add_box(pivot, "Fingers", Vector3(0, -0.545, -0.005), Vector3(0.040, 0.055, 0.052), skin_mat, 38.0)
	_add_box(pivot, "Thumb", Vector3(0, -0.495, -0.042), Vector3(0.022, 0.036, 0.024), skin_mat, 38.0)

static func _build_leg(pivot: Node3D, leg_mat: Material, is_saree: bool) -> void:
	if not is_saree:
		_add_cyl(pivot, "LegMesh", Vector3(0, -0.34, 0), 0.072, 0.68, leg_mat)
	_add_box(pivot, "Shoe", Vector3(0, -0.72, -0.028), Vector3(0.11, 0.08, 0.22), mat_shoe)
	_add_box(pivot, "ShoeSole", Vector3(0, -0.768, -0.028), Vector3(0.116, 0.024, 0.23), mat_sole, 45.0)

static func _add_box(parent: Node3D, node_name: String, pos: Vector3, size: Vector3, mat: Material, vis_end: float = 0.0) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.name = node_name
	var key := "B_%.3f_%.3f_%.3f" % [size.x, size.y, size.z]
	var b: BoxMesh
	if _mesh_cache.has(key):
		b = _mesh_cache[key] as BoxMesh
	else:
		b = BoxMesh.new()
		b.size = size
		_mesh_cache[key] = b
	m.mesh = b
	m.material_override = mat
	m.position = pos
	if vis_end > 0.0:
		m.visibility_range_end = vis_end
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(m)
	return m

static func _add_cyl(parent: Node3D, node_name: String, pos: Vector3, radius: float, height: float, mat: Material, scl: Vector3 = Vector3.ONE) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.name = node_name
	var c := CylinderMesh.new()
	c.top_radius = radius
	c.bottom_radius = radius
	c.height = height
	c.radial_segments = 10
	m.mesh = c
	m.material_override = mat
	m.position = pos
	m.scale = scl
	parent.add_child(m)
	return m

static func _add_sphere(parent: Node3D, node_name: String, pos: Vector3, radius: float, height: float, mat: Material) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.name = node_name
	var s := SphereMesh.new()
	s.radius = radius
	s.height = height
	s.radial_segments = 10
	s.rings = 6
	m.mesh = s
	m.material_override = mat
	m.position = pos
	parent.add_child(m)
	return m
