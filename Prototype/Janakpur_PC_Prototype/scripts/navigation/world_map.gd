extends Control
## Full-screen Top-Down Illustrated Janakpur World Map (Phase 17).
## Only updates & redraws while visible.

const MapMarkerScript := preload("res://scripts/navigation/map_marker.gd")

@onready var map_canvas: Control = $MapFrame/MapCanvas
@onready var info_label: Label = $TopBar/HBox/InfoLabel
@onready var zoom_label: Label = $TopBar/HBox/ZoomLabel
@onready var dest_label: Label = $BottomBar/HBox/DestLabel

var _map_mgr: Node3D = null
var _nav_mgr: Node3D = null
var _mission_mgr: Node3D = null

var zoom_level: float = 1.0
var map_center_world: Vector2 = Vector2(40.0, 20.0)
var _markers: Array = []
var _refresh_timer: float = 0.0
var _cached_player_pos: Vector3 = Vector3.INF
var _cached_player_yaw: float = 999.0

# Verified road rectangles: [center_x, center_z, width, depth, is_narrow]
const ROADS := [
	[40.0, 0.0, 680.0, 14.0, false],      # MainAvenue_EW
	[0.0, 0.0, 14.0, 680.0, false],       # MainAvenue_NS
	[180.0, 40.0, 280.0, 10.0, false],    # PondRoad_North
	[180.0, 220.0, 280.0, 10.0, false],   # PondRoad_South
	[45.0, 130.0, 10.0, 190.0, false],    # PondRoad_West
	[325.0, 130.0, 10.0, 190.0, false],   # PondRoad_East
	[-135.0, -45.0, 10.0, 170.0, false],  # JanakiApproach_NS
	[-70.0, -130.0, 140.0, 6.0, true],    # MarketLane_North
	[-90.0, 95.0, 180.0, 6.0, true],      # MarketLane_South
	[-75.0, -45.0, 6.0, 170.0, true],     # BazaarAlley_01
	[0.0, 315.0, 360.0, 22.0, false],     # Airport Runway
	[15.0, 282.0, 70.0, 22.0, false]      # Airport Apron
]

# Verified building footprints: [cx, cz, w, d, type (0=shop, 1=house, 2=landmark, 3=police)]
const BUILDINGS := [
	[-42, 22, 20, 14, 0], [-72, 22, 22, 14, 0], [-102, 22, 18, 14, 0],
	[36, -22, 21, 14, 0], [66, -22, 20, 14, 0], [96, -22, 22, 14, 0],
	[-42, -22, 20, 14, 0], [-72, -22, 19, 14, 0],
	[-102, -75, 14, 18, 0], [-102, -105, 14, 20, 0],
	[24, 42, 14, 20, 0], [24, 72, 14, 19, 0],
	[-155, 65, 16, 12, 1], [-125, 65, 15, 13, 1], [-95, 65, 17, 12, 1],
	[-155, 125, 16, 14, 1], [-125, 125, 14, 12, 1],
	[-45, -155, 16, 13, 1], [-75, -155, 15, 12, 1],
	[165, -45, 16, 13, 1], [195, -45, 15, 12, 1], [225, -45, 17, 13, 1],
	[-179, -100, 64, 52, 2], [-215, -70, 24, 24, 2], [99, 66, 28, 28, 2],
	[-155, 32, 22, 12, 3]
]

func _ready() -> void:
	set_process(false)
	_init_static_markers()
	if map_canvas:
		map_canvas.draw.connect(_on_canvas_draw)
		map_canvas.gui_input.connect(_on_canvas_gui_input)

func bind_managers(m_mgr: Node3D, n_mgr: Node3D, mis_mgr: Node3D) -> void:
	_map_mgr = m_mgr
	_nav_mgr = n_mgr
	_mission_mgr = mis_mgr

func _init_static_markers() -> void:
	_markers = [
		MapMarkerScript.new("janaki", "Janaki Mandir", Vector3(-179, 0, -100), MapMarkerScript.MarkerType.LANDMARK, Color(1.0, 0.88, 0.45)),
		MapMarkerScript.new("vivah", "Vivah Mandap", Vector3(-215, 0, -70), MapMarkerScript.MarkerType.LANDMARK, Color(1.0, 0.82, 0.40)),
		MapMarkerScript.new("ram", "Ram Mandir", Vector3(99, 0, 66), MapMarkerScript.MarkerType.LANDMARK, Color(0.95, 0.45, 0.35)),
		MapMarkerScript.new("chowk", "Janak Chowk", Vector3(0, 0, 0), MapMarkerScript.MarkerType.LANDMARK, Color(0.95, 0.92, 0.72)),
		MapMarkerScript.new("dhanush", "Dhanush Sagar", Vector3(80, 0, 155), MapMarkerScript.MarkerType.POND, Color(0.35, 0.74, 0.98)),
		MapMarkerScript.new("ganga", "Ganga Sagar", Vector3(268, 0, 133), MapMarkerScript.MarkerType.POND, Color(0.35, 0.74, 0.98)),
		MapMarkerScript.new("police", "Police Station", Vector3(-155, 0, 32), MapMarkerScript.MarkerType.POLICE, Color(0.32, 0.58, 1.0)),
		MapMarkerScript.new("market", "Market Area", Vector3(-72, 0, -45), MapMarkerScript.MarkerType.DISTRICT, Color(0.86, 0.76, 0.58)),
		MapMarkerScript.new("residential", "Residential Area", Vector3(-125, 0, 95), MapMarkerScript.MarkerType.DISTRICT, Color(0.74, 0.84, 0.70)),
		MapMarkerScript.new("airport", "Janakpur Airport (JKR)", Vector3(0, 0, 315), MapMarkerScript.MarkerType.LANDMARK, Color(0.85, 0.90, 0.98)),
		MapMarkerScript.new("railway_station", "Janakpur Railway Station", Vector3(120, 0, -248), MapMarkerScript.MarkerType.LANDMARK, Color(0.95, 0.56, 0.28)),
		MapMarkerScript.new("railway_crossing", "Railway Crossing", Vector3(0, 0, -235), MapMarkerScript.MarkerType.DISTRICT, Color(0.95, 0.42, 0.35))
	]

func open_view() -> void:
	visible = true
	set_process(true)
	_update_labels()
	map_canvas.queue_redraw()

func close_view() -> void:
	visible = false
	set_process(false)

func set_zoom(new_zoom: float) -> void:
	zoom_level = clampf(new_zoom, 0.6, 2.6)
	_update_labels()
	map_canvas.queue_redraw()

func _process(delta: float) -> void:
	_refresh_timer += delta
	if _refresh_timer < 0.15:
		return
	_refresh_timer = 0.0
	if _nav_mgr:
		var p: Vector3 = _nav_mgr.get_effective_player_position()
		var y: float = _nav_mgr.get_effective_player_yaw()
		if p.distance_squared_to(_cached_player_pos) > 0.25 or absf(y - _cached_player_yaw) > 0.03:
			_cached_player_pos = p
			_cached_player_yaw = y
			_update_labels()
			map_canvas.queue_redraw()

func _update_labels() -> void:
	zoom_label.text = "Zoom: %.0f%%" % (zoom_level * 100.0)
	if _nav_mgr:
		var p: Vector3 = _nav_mgr.get_effective_player_position()
		info_label.text = "JANAKPUR MAP  |  Pos: (%.0f, %.0f)" % [p.x, p.z]
		var gps_txt: String = _nav_mgr.get_gps_hud_text()
		dest_label.text = gps_txt if gps_txt != "" else "Left-Click: Set Destination  |  Right-Click: Clear  |  Scroll: Zoom  |  M/Esc: Close"

func world_to_screen(wx: float, wz: float) -> Vector2:
	var sz := map_canvas.size
	var base_scale := minf(sz.x / 720.0, sz.y / 620.0) * zoom_level
	return sz * 0.5 + Vector2(wx - map_center_world.x, wz - map_center_world.y) * base_scale

func screen_to_world(sp: Vector2) -> Vector3:
	var sz := map_canvas.size
	var base_scale := minf(sz.x / 720.0, sz.y / 620.0) * zoom_level
	if base_scale <= 0.001:
		return Vector3.ZERO
	var d := (sp - sz * 0.5) / base_scale
	return Vector3(map_center_world.x + d.x, 0.0, map_center_world.y + d.y)

func _on_canvas_gui_input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_zoom(zoom_level + 0.15)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_zoom(zoom_level - 0.15)
		elif event.button_index == MOUSE_BUTTON_LEFT and _nav_mgr:
			var w_pos := screen_to_world(event.position)
			var snap_label := "Custom Waypoint (%.0f, %.0f)" % [w_pos.x, w_pos.z]
			for m in _markers:
				var ms := world_to_screen(m.world_pos.x, m.world_pos.z)
				if ms.distance_to(event.position) < 18.0:
					w_pos = m.world_pos
					snap_label = m.label
					break
			_nav_mgr.set_destination(w_pos, snap_label)
			_update_labels()
			map_canvas.queue_redraw()
		elif event.button_index == MOUSE_BUTTON_RIGHT and _nav_mgr:
			_nav_mgr.clear_destination()
			_update_labels()
			map_canvas.queue_redraw()

func _on_canvas_draw() -> void:
	var sz := map_canvas.size
	var base_scale := minf(sz.x / 720.0, sz.y / 620.0) * zoom_level
	var font := ThemeDB.fallback_font

	# 1. Background & Subtle Grid
	map_canvas.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.14, 0.16, 0.15))
	for gx in range(-300, 400, 100):
		var sx := world_to_screen(float(gx), 0.0).x
		map_canvas.draw_line(Vector2(sx, 0), Vector2(sx, sz.y), Color(0.20, 0.22, 0.21), 1.0)
	for gz in range(-300, 400, 100):
		var sy := world_to_screen(0.0, float(gz)).y
		map_canvas.draw_line(Vector2(0, sy), Vector2(sz.x, sy), Color(0.20, 0.22, 0.21), 1.0)

	# 2. Plazas & District Tints
	var jm_plaza := _world_rect(-179, -40, 95, 70)
	map_canvas.draw_rect(jm_plaza, Color(0.24, 0.23, 0.20))

	# 3. Ponds (Dhanush Sagar & Ganga Sagar)
	for pond_spec in [[80.0, 155.0, 85.0, 60.0], [268.0, 133.0, 105.0, 72.0]]:
		var ghat_r := _world_rect(pond_spec[0], pond_spec[1], pond_spec[2] + 10.0, pond_spec[3] + 10.0)
		var water_r := _world_rect(pond_spec[0], pond_spec[1], pond_spec[2], pond_spec[3])
		map_canvas.draw_rect(ghat_r, Color(0.36, 0.34, 0.30))
		map_canvas.draw_rect(water_r, Color(0.12, 0.44, 0.68))

	# 4. Roads
	for r: Array in ROADS:
		var rr := _world_rect(r[0], r[1], r[2], r[3])
		var col := Color(0.26, 0.27, 0.29) if r[4] else Color(0.21, 0.22, 0.24)
		map_canvas.draw_rect(rr, col)

	# 4.5 Railway Track & Station Footprint (z = -235)
	var track_l := world_to_screen(-330.0, -235.0)
	var track_r := world_to_screen(330.0, -235.0)
	map_canvas.draw_line(track_l, track_r, Color(0.72, 0.54, 0.38), 3.0)
	map_canvas.draw_rect(_world_rect(120.0, -248.0, 42.0, 18.0), Color(0.78, 0.48, 0.32))

	# 5. Buildings & Landmarks
	for b: Array in BUILDINGS:
		var br := _world_rect(b[0], b[1], b[2], b[3])
		var bcol := Color(0.42, 0.38, 0.34)
		if b[4] == 1:
			bcol = Color(0.35, 0.40, 0.36)
		elif b[4] == 2:
			bcol = Color(0.86, 0.80, 0.64)
		elif b[4] == 3:
			bcol = Color(0.24, 0.38, 0.66)
		map_canvas.draw_rect(br, bcol)

	# 6. Navigation Route Polyline
	if _nav_mgr and _nav_mgr.has_waypoint and _nav_mgr.active_route.size() >= 2:
		var pts := PackedVector2Array()
		for p3: Vector3 in _nav_mgr.active_route:
			pts.append(world_to_screen(p3.x, p3.z))
		map_canvas.draw_polyline(pts, Color(0.18, 0.88, 0.96), 3.0)

	# 7. Landmark / District / Police Markers
	for m in _markers:
		var sp := world_to_screen(m.world_pos.x, m.world_pos.z)
		if m.marker_type == MapMarkerScript.MarkerType.DISTRICT:
			map_canvas.draw_string(font, sp + Vector2(-38, 4), m.label.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, m.color)
		else:
			map_canvas.draw_circle(sp, 5.0, m.color)
			map_canvas.draw_string(font, sp + Vector2(8, 4), m.label, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE)

	# 8. Mission Marker (Phase 16 integration)
	if _mission_mgr:
		var m_pos := Vector3.ZERO
		var show_m := false
		var obj = _mission_mgr.get_current_objective()
		if obj:
			m_pos = obj.get_effective_position()
			show_m = true
		else:
			var avail = _mission_mgr.get_mission("helpful_neighbour")
			if avail and avail.status == 1 and avail.objectives.size() > 0:
				m_pos = avail.objectives[0].get_effective_position()
				show_m = true
		if show_m:
			var mp := world_to_screen(m_pos.x, m_pos.z)
			map_canvas.draw_circle(mp, 8.0, Color(1.0, 0.82, 0.16))
			map_canvas.draw_string(font, mp + Vector2(10, -4), "MISSION", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1.0, 0.86, 0.25))

	# 9. Manual Waypoint Marker
	if _nav_mgr and _nav_mgr.has_waypoint:
		var wp := world_to_screen(_nav_mgr.waypoint_pos.x, _nav_mgr.waypoint_pos.z)
		map_canvas.draw_circle(wp, 7.0, Color(0.18, 0.88, 0.96))
		map_canvas.draw_string(font, wp + Vector2(10, 4), "WAYPOINT", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(0.45, 0.94, 1.0))

	# 9.5 Live Train Marker
	var rail_mgr := _map_mgr.get_node_or_null("../RailwayManager") if _map_mgr else null
	if rail_mgr and rail_mgr.train and rail_mgr.train.locomotive:
		var tpos: Vector3 = rail_mgr.train.locomotive.global_position
		var tp := world_to_screen(tpos.x, tpos.z)
		map_canvas.draw_rect(Rect2(tp - Vector2(9, 4), Vector2(18, 8)), Color(0.95, 0.25, 0.20))
		map_canvas.draw_string(font, tp + Vector2(12, 4), "TRAIN", HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.75, 0.65))

	# 10. Player Directional Arrow
	if _nav_mgr:
		var p3: Vector3 = _nav_mgr.get_effective_player_position()
		var yaw: float = _nav_mgr.get_effective_player_yaw()
		var pp := world_to_screen(p3.x, p3.z)
		var fwd := Vector2(-sin(yaw), -cos(yaw))
		var right := Vector2(-fwd.y, fwd.x)
		var tri := PackedVector2Array([
			pp + fwd * 10.0,
			pp - fwd * 6.0 + right * 6.5,
			pp - fwd * 6.0 - right * 6.5
		])
		map_canvas.draw_colored_polygon(tri, Color(1.0, 0.34, 0.18))

func _world_rect(cx: float, cz: float, w: float, d: float) -> Rect2:
	var tl := world_to_screen(cx - w * 0.5, cz - d * 0.5)
	var br := world_to_screen(cx + w * 0.5, cz + d * 0.5)
	return Rect2(tl, br - tl)
