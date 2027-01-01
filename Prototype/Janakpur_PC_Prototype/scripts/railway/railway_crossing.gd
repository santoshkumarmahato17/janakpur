extends Node3D
## Railway Level Crossing at MainAvenue_NS x Track (0, 0, -235) (Phase 26).
## Animates barriers, flashes warning lights, plays bell audio, and halts traffic/NPCs safely.

signal crossing_state_changed(closed: bool)

const CROSSING_POS := Vector3(0.0, 0.0, -235.0)
const TRIGGER_DIST_X: float = 115.0

var is_closed: bool = false
var _bar_north: Node3D = null
var _bar_south: Node3D = null
var _lamp_mat_n: StandardMaterial3D
var _lamp_mat_s: StandardMaterial3D
var _flash_timer: float = 0.0
var _bell_timer: float = 0.0
var _current_angle_deg: float = 78.0

func _ready() -> void:
	position = CROSSING_POS
	_build_crossing()

func _build_crossing() -> void:
	var post_mat := StandardMaterial3D.new()
	post_mat.albedo_color = Color(0.24, 0.25, 0.28)
	post_mat.roughness = 0.6

	var stripe_mat := StandardMaterial3D.new()
	stripe_mat.albedo_color = Color(0.92, 0.24, 0.16)
	stripe_mat.roughness = 0.45

	_lamp_mat_n = StandardMaterial3D.new()
	_lamp_mat_n.albedo_color = Color(0.45, 0.10, 0.10)
	_lamp_mat_n.emission_enabled = false
	_lamp_mat_n.emission = Color(1.0, 0.15, 0.10)

	_lamp_mat_s = _lamp_mat_n.duplicate() as StandardMaterial3D

	_bar_north = _build_gate_post("GateNorth", Vector3(-7.4, 0.0, -7.2), 1.0, post_mat, stripe_mat, _lamp_mat_n)
	_bar_south = _build_gate_post("GateSouth", Vector3(7.4, 0.0, 7.2), -1.0, post_mat, stripe_mat, _lamp_mat_s)

func _build_gate_post(gname: String, pos: Vector3, dir_x: float, post_mat: Material, stripe_mat: Material, lamp_mat: Material) -> Node3D:
	var root := Node3D.new()
	root.name = gname
	root.position = pos
	add_child(root)

	var post := MeshInstance3D.new()
	var pm := CylinderMesh.new()
	pm.top_radius = 0.14
	pm.bottom_radius = 0.16
	pm.height = 2.8
	post.mesh = pm
	post.material_override = post_mat
	post.position = Vector3(0, 1.4, 0)
	root.add_child(post)

	var lamp := MeshInstance3D.new()
	var lm := SphereMesh.new()
	lm.radius = 0.22
	lm.height = 0.44
	lamp.mesh = lm
	lamp.material_override = lamp_mat
	lamp.position = Vector3(0, 2.75, 0)
	root.add_child(lamp)

	var pivot := Node3D.new()
	pivot.name = "BarPivot"
	pivot.position = Vector3(0, 1.15, 0)
	root.add_child(pivot)

	var arm := MeshInstance3D.new()
	var am := BoxMesh.new()
	am.size = Vector3(7.2, 0.14, 0.14)
	arm.mesh = am
	arm.material_override = stripe_mat
	arm.position = Vector3(dir_x * 3.6, 0, 0)
	pivot.add_child(arm)

	pivot.rotation.z = deg_to_rad(78.0 * dir_x)
	return pivot

func update_crossing(train_pos: Vector3, player_pos: Vector3, delta: float) -> void:
	var dist_x := absf(train_pos.x - CROSSING_POS.x)
	var should_close := dist_x <= TRIGGER_DIST_X
	if should_close != is_closed:
		is_closed = should_close
		crossing_state_changed.emit(is_closed)

	var target_deg: float = 0.0 if is_closed else 78.0
	_current_angle_deg = move_toward(_current_angle_deg, target_deg, 70.0 * delta)
	if _bar_north:
		_bar_north.rotation.z = deg_to_rad(_current_angle_deg)
	if _bar_south:
		_bar_south.rotation.z = deg_to_rad(-_current_angle_deg)

	if is_closed:
		_flash_timer += delta
		var blink_on := fmod(_flash_timer, 0.6) < 0.3
		_lamp_mat_n.emission_enabled = blink_on
		_lamp_mat_n.albedo_color = Color(1.0, 0.2, 0.15) if blink_on else Color(0.45, 0.10, 0.10)
		_lamp_mat_s.emission_enabled = not blink_on
		_lamp_mat_s.albedo_color = Color(1.0, 0.2, 0.15) if not blink_on else Color(0.45, 0.10, 0.10)

		_bell_timer += delta
		if _bell_timer >= 0.95:
			_bell_timer = 0.0
			if player_pos.distance_to(CROSSING_POS) <= 95.0:
				var am := get_node_or_null("/root/AudioManager")
				if am:
					am.play_sfx_3d("ui_click", CROSSING_POS + Vector3(0, 2.5, 0), -4.0, 1.65)
	else:
		_lamp_mat_n.emission_enabled = false
		_lamp_mat_n.albedo_color = Color(0.45, 0.10, 0.10)
		_lamp_mat_s.emission_enabled = false
		_lamp_mat_s.albedo_color = Color(0.45, 0.10, 0.10)

## TrafficVehicle signal-compatible interface:
## returns 1 (RED) when closed so traffic stops cleanly before the crossing, 0 (GREEN) when open.
func get_state_for_direction(_move_dir: Vector3) -> int:
	return 1 if is_closed else 0

func is_intersection_occupied(_veh: Node3D) -> bool:
	return false
