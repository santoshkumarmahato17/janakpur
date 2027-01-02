extends Node3D
## Janakpur Bus Stop & Public Transport Boarding Manager (Phase 30).
## Places 3 original Janakpur-inspired bus stops and handles safe bus/minibus boarding.

const JMats := preload("res://scripts/janakpur_materials.gd")

const BUS_STOPS := [
	{"id": "chowk_stop", "name": "Janak Chowk Bus Stop", "pos": Vector3(18.0, 0.0, -12.5), "yaw": 0.0, "exit_pos": Vector3(18.0, 1.0, -10.5)},
	{"id": "janaki_stop", "name": "Janaki Mandir Approach Stop", "pos": Vector3(-122.0, 0.0, -12.5), "yaw": 0.0, "exit_pos": Vector3(-122.0, 1.0, -10.5)},
	{"id": "station_stop", "name": "Railway Station Bus Stop", "pos": Vector3(12.5, 0.0, -210.0), "yaw": -PI * 0.5, "exit_pos": Vector3(10.0, 1.0, -210.0)}
]

var stop_positions: Array[Vector3] = []
var boarded_bus: CharacterBody3D = null
var _boarded_player: CharacterBody3D = null
var _bus_cam: Camera3D = null
var _traf_mgr: Node3D = null

func _ready() -> void:
	JMats.ensure_initialized()
	_traf_mgr = get_node_or_null("../TrafficManager")
	for st: Dictionary in BUS_STOPS:
		stop_positions.append(st["pos"] as Vector3)
		_build_bus_stop(st)

	_bus_cam = Camera3D.new()
	_bus_cam.name = "BusRideCamera"
	_bus_cam.far = 450.0
	add_child(_bus_cam)

func _build_bus_stop(st: Dictionary) -> void:
	var root := Node3D.new()
	root.name = "BusStop_%s" % str(st["id"])
	root.position = st["pos"]
	root.rotation.y = float(st["yaw"])
	add_child(root)

	# Waiting pad + Shelter canopy + 2 pillars + Bench + Signboard
	_add_box(root, "WaitingPad", Vector3(0, 0.04, 0), Vector3(5.6, 0.08, 2.4), JMats.mat_plaza, true)
	_add_box(root, "Roof", Vector3(0, 2.55, 0), Vector3(5.2, 0.16, 2.0), JMats.shop_awning_mats[2], false)
	_add_box(root, "BackPanel", Vector3(0, 1.35, -0.88), Vector3(4.8, 2.2, 0.10), JMats.mat_janaki_cream, true)
	_add_box(root, "MithilaTrim", Vector3(0, 2.42, 0.98), Vector3(5.1, 0.16, 0.06), JMats.mat_mithila_band, false)
	_add_box(root, "Bench", Vector3(0, 0.45, -0.35), Vector3(3.2, 0.42, 0.60), JMats.mat_wood, true)
	for sx: float in [-2.3, 2.3]:
		_add_box(root, "Pillar_%d" % int(sx * 10), Vector3(sx, 1.3, 0.8), Vector3(0.16, 2.45, 0.16), JMats.mat_pole, true)

	_add_box(root, "SignPost", Vector3(2.9, 1.4, 0.8), Vector3(0.10, 2.8, 0.10), JMats.mat_pole, true)
	_add_box(root, "SignBoard", Vector3(2.9, 2.6, 0.8), Vector3(0.95, 0.55, 0.08), JMats.shop_sign_mats[0], false)

func _process(_delta: float) -> void:
	if boarded_bus and is_instance_valid(boarded_bus) and _boarded_player and is_instance_valid(_boarded_player):
		_boarded_player.global_position = boarded_bus.global_position + Vector3(0, 1.2, 0)
		var back_dir: Vector3 = boarded_bus.global_transform.basis.z
		_bus_cam.look_at_from_position(
			boarded_bus.global_position + back_dir * 8.5 + Vector3(0, 3.8, 0),
			boarded_bus.global_position + Vector3(0, 1.4, 0),
			Vector3.UP
		)

func find_boardable_bus(player_pos: Vector3) -> CharacterBody3D:
	if _traf_mgr == null:
		return null
	for v: CharacterBody3D in _traf_mgr._vehicles:
		if not is_instance_valid(v) or not v.visible:
			continue
		if v.vehicle_type == v.VehicleType.CITY_BUS or v.vehicle_type == v.VehicleType.MINIBUS:
			if v.is_stopped_at_bus_stop() and v.global_position.distance_to(player_pos) <= 8.5:
				return v
	return null

func is_player_on_bus() -> bool:
	return boarded_bus != null and _boarded_player != null

func board_bus(player: CharacterBody3D, bus: CharacterBody3D) -> bool:
	if player == null or player.in_vehicle or bus == null or not bus.is_stopped_at_bus_stop():
		return false
	boarded_bus = bus
	_boarded_player = player
	player.visible = false
	player.body_collision.disabled = true
	player.set_physics_process(false)
	player.camera_rig.set_physics_process(false)
	player.player_camera.current = false
	_bus_cam.current = true
	return true

func exit_bus(player: CharacterBody3D) -> bool:
	if boarded_bus == null or _boarded_player != player:
		return false
	if boarded_bus._current_speed > 1.0:
		return false
	var side_exit: Vector3 = boarded_bus.global_position + boarded_bus.global_transform.basis.x * 2.4 + Vector3(0, 0.9, 0)
	boarded_bus = null
	_boarded_player = null
	_bus_cam.current = false
	player.global_position = side_exit
	player.velocity = Vector3.ZERO
	player.visible = true
	player.body_collision.disabled = false
	player.set_physics_process(true)
	player.camera_rig.set_physics_process(true)
	player.player_camera.current = true
	return true

func _add_box(parent: Node3D, bname: String, pos: Vector3, sz: Vector3, mat: Material, with_col: bool) -> void:
	if with_col:
		var sb := StaticBody3D.new()
		sb.name = bname
		sb.position = pos
		parent.add_child(sb)
		var mi := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = sz
		mi.mesh = b
		mi.material_override = mat
		sb.add_child(mi)
		var col := CollisionShape3D.new()
		var s := BoxShape3D.new()
		s.size = sz
		col.shape = s
		sb.add_child(col)
	else:
		var mi := MeshInstance3D.new()
		mi.name = bname
		var b := BoxMesh.new()
		b.size = sz
		mi.mesh = b
		mi.material_override = mat
		mi.position = pos
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		parent.add_child(mi)

