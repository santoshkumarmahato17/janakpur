extends Node3D
## Interactive Hinged Door for Exterior Entrances & Interior Exits (Phase 25).

signal door_triggered(door: Node3D)

var building_id: String = ""
var display_label: String = "Building"
var is_exit_door: bool = false
var is_open: bool = false

var _hinge: Node3D = null
var _target_yaw: float = 0.0

func setup(b_id: String, label: String, exit_mode: bool = false) -> void:
	building_id = b_id
	display_label = label
	is_exit_door = exit_mode
	_build_visuals()

func _build_visuals() -> void:
	var frame_mat := StandardMaterial3D.new()
	frame_mat.albedo_color = Color(0.28, 0.20, 0.14)
	frame_mat.roughness = 0.75

	var leaf_mat := StandardMaterial3D.new()
	leaf_mat.albedo_color = Color(0.46, 0.28, 0.16) if not is_exit_door else Color(0.32, 0.44, 0.56)
	leaf_mat.roughness = 0.65

	var handle_mat := StandardMaterial3D.new()
	handle_mat.albedo_color = Color(0.88, 0.72, 0.24)
	handle_mat.metallic = 0.8
	handle_mat.roughness = 0.25

	# Door frame posts + lintel
	for sx in [-0.72, 0.72]:
		_add_box(self, Vector3(sx, 1.2, 0), Vector3(0.12, 2.4, 0.22), frame_mat)
	_add_box(self, Vector3(0, 2.38, 0), Vector3(1.56, 0.14, 0.22), frame_mat)

	# Hinged door leaf
	_hinge = Node3D.new()
	_hinge.name = "DoorHinge"
	_hinge.position = Vector3(-0.62, 0, 0)
	add_child(_hinge)

	_add_box(_hinge, Vector3(0.62, 1.15, 0), Vector3(1.22, 2.26, 0.08), leaf_mat)
	_add_box(_hinge, Vector3(1.08, 1.10, -0.06), Vector3(0.10, 0.06, 0.08), handle_mat)

func set_open(open_state: bool) -> void:
	is_open = open_state
	_target_yaw = deg_to_rad(82.0) if open_state else 0.0
	if _hinge:
		_hinge.rotation.y = _target_yaw

func trigger() -> void:
	set_open(not is_open)
	var am := get_node_or_null("/root/AudioManager")
	if am:
		am.play_sfx_2d("ui_click", -10.0, 0.85)
	door_triggered.emit(self)

func get_prompt_text() -> String:
	if is_exit_door:
		return "Exit %s" % display_label
	return "Enter %s" % display_label

func _add_box(parent: Node3D, pos: Vector3, sz: Vector3, mat: Material) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = sz
	mi.mesh = b
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
