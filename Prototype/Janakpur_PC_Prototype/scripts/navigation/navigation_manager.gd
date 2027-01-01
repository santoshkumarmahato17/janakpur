extends Node3D
## Lightweight GPS & Road-Graph Navigation Manager (Phase 17).
## Uses verified Janakpur road intersections for shortest-path routing,
## integrates with Phase 16 MissionManager, and works on foot or in any vehicle.

signal destination_changed(has_dest: bool, label: String, world_pos: Vector3)
signal destination_arrived(label: String)
signal route_updated(route: PackedVector3Array)

@export var arrival_radius: float = 10.0
@export var update_interval: float = 0.25

const MissionTriggerScript := preload("res://scripts/missions/mission_trigger.gd")

var has_waypoint: bool = false
var waypoint_pos: Vector3 = Vector3.ZERO
var waypoint_label: String = ""
var active_route: PackedVector3Array = PackedVector3Array()
var is_road_route: bool = false

var _road_nodes: Array[Vector3] = []
var _road_adj: Dictionary = {} # int -> Array[int]
var _player: CharacterBody3D = null
var _mission_mgr: Node3D = null
var _waypoint_beacon: Node3D = null
var _check_timer: float = 0.0
var _cached_start_node: int = -1
var _cached_end_node: int = -1
var _cached_dest_pos: Vector3 = Vector3.INF

func _ready() -> void:
	_player = get_node_or_null("../Player")
	_mission_mgr = get_node_or_null("../MissionManager")
	_build_road_graph()

	_waypoint_beacon = MissionTriggerScript.new()
	_waypoint_beacon.name = "NavigationBeacon"
	add_child(_waypoint_beacon)
	_waypoint_beacon.set_marker_visible(false, false, false)
	set_process(false)

func _build_road_graph() -> void:
	# Exact verified intersections from janakpur_world_builder.gd
	_road_nodes = [
		Vector3(-260, 0, 0),    # 0: MainAvenue West End
		Vector3(-135, 0, 0),    # 1: MainAvenue x JanakiApproach
		Vector3(-75, 0, 0),     # 2: MainAvenue x BazaarAlley_01
		Vector3(0, 0, 0),       # 3: Janak Chowk (MainAvenue EW x NS)
		Vector3(45, 0, 0),      # 4: MainAvenue x PondRoad_West
		Vector3(325, 0, 0),     # 5: MainAvenue x PondRoad_East
		Vector3(-135, 0, -130), # 6: JanakiApproach x MarketLane_North
		Vector3(-75, 0, -130),  # 7: BazaarAlley_01 x MarketLane_North
		Vector3(0, 0, -130),    # 8: MainAvenue_NS x MarketLane_North
		Vector3(-135, 0, 40),   # 9: JanakiApproach South (near PoliceStation)
		Vector3(-75, 0, 40),    # 10: BazaarAlley_01 South
		Vector3(0, 0, 95),      # 11: MainAvenue_NS x MarketLane_South
		Vector3(-135, 0, 95),   # 12: MarketLane_South West
		Vector3(45, 0, 40),     # 13: PondRoad_North x PondRoad_West
		Vector3(325, 0, 40),    # 14: PondRoad_North x PondRoad_East
		Vector3(45, 0, 220),    # 15: PondRoad_South x PondRoad_West
		Vector3(325, 0, 220),   # 16: PondRoad_South x PondRoad_East
		Vector3(0, 0, 220),     # 17: MainAvenue_NS South
		Vector3(0, 0, -235),    # 18: MainAvenue_NS x Railway Crossing
		Vector3(120, 0, -252)   # 19: Janakpur Dham Railway Station
	]
	for i in _road_nodes.size():
		_road_adj[i] = []

	var edges := [
		[0, 1], [1, 2], [2, 3], [3, 4], [4, 5],
		[1, 6], [6, 7], [7, 8], [8, 3],
		[2, 7], [1, 9], [2, 10],
		[3, 11], [11, 12], [11, 17],
		[4, 13], [13, 14], [14, 5],
		[13, 15], [15, 16], [16, 14],
		[15, 17],
		[8, 18], [18, 19]
	]
	for e: Array in edges:
		(_road_adj[e[0]] as Array).append(e[1])
		(_road_adj[e[1]] as Array).append(e[0])

func get_effective_player_position() -> Vector3:
	if _player == null:
		return Vector3.ZERO
	if _player.in_vehicle and _player.current_vehicle and is_instance_valid(_player.current_vehicle):
		return _player.current_vehicle.global_position
	return _player.global_position

func get_effective_player_yaw() -> float:
	if _player == null:
		return 0.0
	if _player.in_vehicle and _player.current_vehicle and is_instance_valid(_player.current_vehicle):
		return _player.current_vehicle.rotation.y
	if _player.visual_root:
		return _player.visual_root.rotation.y
	return _player.rotation.y

func set_destination(world_pos: Vector3, label: String = "Custom Waypoint") -> void:
	has_waypoint = true
	waypoint_pos = Vector3(world_pos.x, 0.1, world_pos.z)
	waypoint_label = label
	_waypoint_beacon.global_position = waypoint_pos
	_waypoint_beacon.set_marker_visible(true, false, false)
	set_process(true)
	_recompute_route()
	destination_changed.emit(true, waypoint_label, waypoint_pos)

func clear_destination() -> void:
	if not has_waypoint and active_route.is_empty():
		return
	has_waypoint = false
	waypoint_label = ""
	active_route.clear()
	is_road_route = false
	_cached_start_node = -1
	_cached_end_node = -1
	_cached_dest_pos = Vector3.INF
	_waypoint_beacon.set_marker_visible(false, false, false)
	set_process(false)
	destination_changed.emit(false, "", Vector3.ZERO)
	route_updated.emit(active_route)

func _recompute_route() -> void:
	if not has_waypoint:
		active_route.clear()
		is_road_route = false
		route_updated.emit(active_route)
		return

	var start_pos := get_effective_player_position()
	start_pos.y = 0.0
	var end_pos := Vector3(waypoint_pos.x, 0.0, waypoint_pos.z)

	# Straight-line if very close (< 35m)
	if start_pos.distance_to(end_pos) < 35.0:
		active_route = PackedVector3Array([start_pos, end_pos])
		is_road_route = false
		route_updated.emit(active_route)
		return

	var start_idx := _find_nearest_node(start_pos)
	var end_idx := _find_nearest_node(end_pos)
	if start_idx == _cached_start_node and end_idx == _cached_end_node and _cached_dest_pos.distance_squared_to(end_pos) < 0.25 and active_route.size() >= 2:
		return
	_cached_start_node = start_idx
	_cached_end_node = end_idx
	_cached_dest_pos = end_pos
	var node_path := _dijkstra(start_idx, end_idx)

	var pts := PackedVector3Array()
	pts.append(start_pos)
	for idx in node_path:
		pts.append(_road_nodes[idx])
	pts.append(end_pos)
	active_route = pts
	is_road_route = (node_path.size() >= 2)
	route_updated.emit(active_route)

func _find_nearest_node(pos: Vector3) -> int:
	var best_idx := 0
	var best_d := INF
	for i in _road_nodes.size():
		var d := pos.distance_squared_to(_road_nodes[i])
		if d < best_d:
			best_d = d
			best_idx = i
	return best_idx

func _dijkstra(start_idx: int, end_idx: int) -> Array[int]:
	var n := _road_nodes.size()
	var dist: Array[float] = []
	var prev: Array[int] = []
	var visited: Array[bool] = []
	dist.resize(n)
	prev.resize(n)
	visited.resize(n)
	for i in n:
		dist[i] = INF
		prev[i] = -1
		visited[i] = false
	dist[start_idx] = 0.0

	for _step in n:
		var u := -1
		var best := INF
		for i in n:
			if not visited[i] and dist[i] < best:
				best = dist[i]
				u = i
		if u == -1 or u == end_idx:
			break
		visited[u] = true
		for v: int in _road_adj[u]:
			var w := _road_nodes[u].distance_to(_road_nodes[v])
			if dist[u] + w < dist[v]:
				dist[v] = dist[u] + w
				prev[v] = u

	var rev: Array[int] = []
	var cur := end_idx
	while cur != -1:
		rev.append(cur)
		cur = prev[cur]
	rev.reverse()
	return rev

func get_active_target_info() -> Dictionary:
	if has_waypoint:
		return {"active": true, "label": waypoint_label, "pos": waypoint_pos, "is_mission": false}
	if _mission_mgr:
		var obj = _mission_mgr.get_current_objective()
		if obj:
			return {"active": true, "label": obj.description, "pos": obj.get_effective_position(), "is_mission": true}
		var avail = _mission_mgr.get_mission("helpful_neighbour")
		if avail and avail.status == 1 and avail.objectives.size() > 0:
			return {"active": true, "label": "Deepak (Mission)", "pos": avail.objectives[0].get_effective_position(), "is_mission": true}
	return {"active": false, "label": "", "pos": Vector3.ZERO, "is_mission": false}

func get_gps_hud_text() -> String:
	var info := get_active_target_info()
	if not info["active"]:
		return ""
	var p := get_effective_player_position()
	var t: Vector3 = info["pos"]
	var dx := t.x - p.x
	var dz := t.z - p.z
	var dist := sqrt(dx * dx + dz * dz)
	var compass := _get_compass_dir(dx, dz)
	var tag := "MISSION" if info["is_mission"] else "GPS"
	return "[%s] %s — %.0fm %s" % [tag, String(info["label"]), dist, compass]

func _get_compass_dir(dx: float, dz: float) -> String:
	var ang := rad_to_deg(atan2(dx, -dz)) # 0 = North (-Z), 90 = East (+X)
	if ang < 0.0:
		ang += 360.0
	var dirs := ["N", "NE", "E", "SE", "S", "SW", "W", "NW"]
	return dirs[int(round(ang / 45.0)) % 8]

func _process(delta: float) -> void:
	if not has_waypoint:
		return
	_check_timer += delta
	if _check_timer < update_interval:
		return
	_check_timer = 0.0

	var p := get_effective_player_position()
	var flat_p := Vector2(p.x, p.z)
	var flat_w := Vector2(waypoint_pos.x, waypoint_pos.z)
	if flat_p.distance_to(flat_w) <= arrival_radius:
		var lbl := waypoint_label
		clear_destination()
		destination_arrived.emit(lbl)
