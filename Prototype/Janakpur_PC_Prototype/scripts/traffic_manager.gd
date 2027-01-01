extends Node3D
## Centralized Traffic Manager: spawns 4-6 AI vehicles on safe Phase 6 road routes,
## manages 2 controlled traffic-signal intersections, prevents overlapping spawns,
## and deactivates distant vehicles.

@export var max_active_traffic: int = 7
@export var despawn_distance: float = 260.0
@export var update_interval: float = 0.5

const TRAFFIC_SCENE := preload("res://scenes/traffic_vehicle.tscn")
const SIGNAL_SCENE := preload("res://scenes/traffic_signal.tscn")
const TrafficVehicleScript := preload("res://scripts/traffic_vehicle.gd")
const VehicleMeshBuilder := preload("res://scripts/vehicle_mesh_builder.gd")

var _vehicles: Array[CharacterBody3D] = []
var _signals: Array[Node3D] = []
var _routes: Array[PackedVector3Array] = []
var _body_mats: Array[StandardMaterial3D] = []
var _cabin_mat: StandardMaterial3D
var _player: Node3D = null
var _player_car: Node3D = null
var _check_timer: float = 0.0

func _ready() -> void:
	_player = get_node_or_null("../Player")
	_player_car = get_node_or_null("../PrototypeCar")
	_init_shared_materials()
	_spawn_traffic_signals()
	_init_traffic_routes()
	_spawn_traffic_pool()
	call_deferred("_register_railway_crossing")

func _register_railway_crossing() -> void:
	var rc := get_node_or_null("../RailwayManager/RailwayCrossing")
	if rc and not (rc in _signals):
		_signals.append(rc)

func _init_shared_materials() -> void:
	var colors := [
		Color(0.78, 0.22, 0.20), # Red sedan
		Color(0.22, 0.45, 0.72), # Blue hatchback
		Color(0.90, 0.88, 0.82), # Cream/white delivery
		Color(0.25, 0.55, 0.35), # Green sedan
		Color(0.85, 0.65, 0.20)  # Taxi yellow-gold
	]
	for c: Color in colors:
		_body_mats.append(VehicleMeshBuilder.make_paint_material(c))

	_cabin_mat = StandardMaterial3D.new()
	_cabin_mat.albedo_color = Color(0.20, 0.24, 0.28)
	_cabin_mat.roughness = 0.4

func _spawn_traffic_signals() -> void:
	# 2 controlled intersections along MainAvenue_EW (clear of JanakChowk monument at (0,0,0))
	var sig1 := SIGNAL_SCENE.instantiate() as Node3D
	sig1.name = "Signal_JanakiApproach"
	sig1.position = Vector3(-135, 0, 0)
	add_child(sig1)
	_signals.append(sig1)

	var sig2 := SIGNAL_SCENE.instantiate() as Node3D
	sig2.name = "Signal_PondRingWest"
	sig2.position = Vector3(45, 0, 0)
	add_child(sig2)
	_signals.append(sig2)

func _init_traffic_routes() -> void:
	# Route 0: MainAvenue_EW full corridor (routing smoothly around JanakChowk monument)
	_routes.append(PackedVector3Array([
		Vector3(-220, 0.1, 3.5),
		Vector3(-135, 0.1, 3.5),
		Vector3(-14, 0.1, 3.5),
		Vector3(-6, 0.1, 6.2),
		Vector3(6, 0.1, 6.2),
		Vector3(14, 0.1, 3.5),
		Vector3(45, 0.1, 3.5),
		Vector3(280, 0.1, 3.5),
		Vector3(280, 0.1, -3.5),
		Vector3(45, 0.1, -3.5),
		Vector3(14, 0.1, -3.5),
		Vector3(6, 0.1, -6.2),
		Vector3(-6, 0.1, -6.2),
		Vector3(-14, 0.1, -3.5),
		Vector3(-135, 0.1, -3.5),
		Vector3(-220, 0.1, -3.5)
	]))

	# Route 1: Eastern Pond Ring Loop (around Ram Mandir, Dhanush Sagar, Ganga Sagar)
	_routes.append(PackedVector3Array([
		Vector3(45, 0.1, 40),
		Vector3(325, 0.1, 40),
		Vector3(325, 0.1, 220),
		Vector3(45, 0.1, 220)
	]))

	# Route 2: Western Market / Pond Connector Loop
	_routes.append(PackedVector3Array([
		Vector3(-135, 0.1, -110),
		Vector3(-135, 0.1, 3.5),
		Vector3(-14, 0.1, 3.5),
		Vector3(-6, 0.1, 6.2),
		Vector3(6, 0.1, 6.2),
		Vector3(45, 0.1, 3.5),
		Vector3(45, 0.1, 215),
		Vector3(320, 0.1, 215),
		Vector3(320, 0.1, 40),
		Vector3(45, 0.1, 40),
		Vector3(45, 0.1, -3.5),
		Vector3(6, 0.1, -6.2),
		Vector3(-6, 0.1, -6.2),
		Vector3(-135, 0.1, -3.5)
	]))

	# Route 3: MainAvenue_NS Public Transport Corridor (crosses Railway Crossing at z = -235)
	_routes.append(PackedVector3Array([
		Vector3(3.5, 0.1, -210),
		Vector3(3.5, 0.1, -18),
		Vector3(6.2, 0.1, -6),
		Vector3(6.2, 0.1, 6),
		Vector3(3.5, 0.1, 18),
		Vector3(3.5, 0.1, 215),
		Vector3(-3.5, 0.1, 215),
		Vector3(-3.5, 0.1, 18),
		Vector3(-6.2, 0.1, 6),
		Vector3(-6.2, 0.1, -6),
		Vector3(-3.5, 0.1, -18),
		Vector3(-3.5, 0.1, -210)
	]))

func _spawn_traffic_pool() -> void:
	var types := [
		TrafficVehicleScript.VehicleType.SEDAN,
		TrafficVehicleScript.VehicleType.ERICKSHAW,
		TrafficVehicleScript.VehicleType.MOTORCYCLE,
		TrafficVehicleScript.VehicleType.HATCHBACK,
		TrafficVehicleScript.VehicleType.DELIVERY,
		TrafficVehicleScript.VehicleType.CITY_BUS,
		TrafficVehicleScript.VehicleType.MINIBUS
	]
	# Pre-selected well-spaced (route_idx, waypoint_idx) pairs clear of PrototypeCar at (18, 0.35, 3)
	var spawn_slots := [
		[0, 0],   # (-220, 3.5)
		[0, 8],   # (280, -3.5)
		[1, 0],   # (45, 40)
		[1, 2],   # (325, 220)
		[2, 0],   # (-135, -110)
		[3, 5],   # (3.5, 215) City Bus (clear of -210 bus stop)
		[0, 14]   # (-135, -3.5) Minibus
	]

	var count := clampi(max_active_traffic, 1, spawn_slots.size())
	for i in count:
		var slot: Array = spawn_slots[i]
		var r_idx: int = slot[0]
		var w_idx: int = slot[1]
		var spawn_pos: Vector3 = _routes[r_idx][w_idx]

		# Safety check: skip if too close to PrototypeCar or another spawned vehicle
		if _player_car and spawn_pos.distance_to(_player_car.global_position) < 14.0:
			continue
		var too_close := false
		for existing: CharacterBody3D in _vehicles:
			if spawn_pos.distance_to(existing.global_position) < 12.0:
				too_close = true
				break
		if too_close:
			continue

		var veh := TRAFFIC_SCENE.instantiate() as CharacterBody3D
		veh.name = "TrafficVehicle_%02d" % (i + 1)
		add_child(veh)
		veh.configure_vehicle(
			veh.name,
			types[i % types.size()],
			_body_mats[i % _body_mats.size()],
			_cabin_mat
		)
		veh.assign_route(_routes[r_idx], w_idx, _signals)
		_vehicles.append(veh)

func _process(delta: float) -> void:
	_check_timer += delta
	if _check_timer < update_interval or _player == null:
		return
	_check_timer = 0.0

	var p_pos := _player.global_position
	for veh: CharacterBody3D in _vehicles:
		var d := veh.global_position.distance_to(p_pos)
		veh.set_player_distance(d)
		if d > despawn_distance and veh.visible:
			veh.set_active_in_world(false)
		elif d <= despawn_distance and not veh.visible:
			veh.set_active_in_world(true)

func get_active_traffic_count() -> int:
	var c := 0
	for veh: CharacterBody3D in _vehicles:
		if veh.visible:
			c += 1
	return c

func get_total_traffic_count() -> int:
	return _vehicles.size()
