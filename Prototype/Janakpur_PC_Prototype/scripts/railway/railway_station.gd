extends Node3D
## Procedural Janakpur Dham Railway Station Environment (Phase 26).
## Located at (120, 0, -248) north of the track at z = -235, clear of all landmarks.

const JMats := preload("res://scripts/janakpur_materials.gd")

const STATION_POS := Vector3(120.0, 0.0, -248.0)
const PLATFORM_SPAWN_POS := Vector3(123.5, 1.35, -240.5)
const INFO_KIOSK_POS := Vector3(120.0, 0.65, -244.0)
const BOARDING_ZONE_POS := Vector3(120.0, 0.65, -238.5)

var _platform_lights: Array[OmniLight3D] = []
var _clock_hand: MeshInstance3D = null
var _platform_mat: StandardMaterial3D = null

func _ready() -> void:
	JMats.ensure_initialized()
	position = STATION_POS
	_build_station()

func _build_station() -> void:
	_platform_mat = StandardMaterial3D.new()
	_platform_mat.albedo_color = Color(0.68, 0.65, 0.60)
	_platform_mat.roughness = 0.85

	var safety_yellow := StandardMaterial3D.new()
	safety_yellow.albedo_color = Color(0.95, 0.78, 0.14)
	safety_yellow.roughness = 0.55

	var terracotta := StandardMaterial3D.new()
	terracotta.albedo_color = Color(0.72, 0.30, 0.24)
	terracotta.roughness = 0.78

	# Raised Passenger Platform (58m x 0.65m x 7.5m -> front edge at z = -237.25)
	_add_box("PlatformDeck", Vector3(0, 0.325, 7.0), Vector3(58.0, 0.65, 7.5), _platform_mat, true)
	# Yellow safety strip along platform edge
	_add_box("PlatformSafetyLine", Vector3(0, 0.66, 10.45), Vector3(57.5, 0.02, 0.28), safety_yellow, false, true)

	# Station Main Building (34m x 6.4m x 10m)
	_add_box("StationBuildingBody", Vector3(0, 3.2, -2.0), Vector3(34.0, 6.4, 10.0), JMats.mat_janaki_cream, true)
	_add_box("StationRoofTrim", Vector3(0, 6.65, -2.0), Vector3(35.2, 0.5, 11.2), terracotta, false, true)
	_add_box("StationCentralDomeBase", Vector3(0, 7.5, -2.0), Vector3(8.5, 1.4, 6.5), JMats.mat_janaki_white, false, true)
	_add_box("StationDomeSpire", Vector3(0, 8.7, -2.0), Vector3(0.4, 1.2, 0.4), JMats.mat_gold, false, true)

	# Entrance Portico & Ticket Counter
	_add_box("TicketCounterDesk", Vector3(-6.0, 1.2, 3.2), Vector3(5.0, 1.1, 1.2), JMats.mat_wood, true)
	_add_box("InfoKioskPillar", Vector3(0.0, 1.45, 4.0), Vector3(1.2, 1.6, 0.8), terracotta, true)

	# Station Signage Board facing platform (+Z)
	_add_box("SignboardBacking", Vector3(0, 5.2, 3.1), Vector3(14.5, 1.25, 0.2), terracotta, false)
	var sign_lbl := Label3D.new()
	sign_lbl.name = "StationSignText"
	sign_lbl.text = "JANAKPUR DHAM RAILWAY STATION"
	sign_lbl.font_size = 44
	sign_lbl.pixel_size = 0.015
	sign_lbl.modulate = Color(1.0, 0.92, 0.55)
	sign_lbl.position = Vector3(0, 5.2, 3.24)
	add_child(sign_lbl)

	# Railway Clock on facade
	var clock_face := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.65
	cm.bottom_radius = 0.65
	cm.height = 0.14
	clock_face.mesh = cm
	clock_face.rotation.x = PI * 0.5
	clock_face.position = Vector3(0, 7.4, 1.35)
	clock_face.material_override = JMats.mat_janaki_white
	add_child(clock_face)

	_clock_hand = MeshInstance3D.new()
	var hm := BoxMesh.new()
	hm.size = Vector3(0.07, 0.48, 0.05)
	_clock_hand.mesh = hm
	_clock_hand.material_override = terracotta
	_clock_hand.position = Vector3(0, 7.4, 1.44)
	add_child(_clock_hand)

	# Platform Canopy Roof & Support Pillars
	_add_box("PlatformCanopy", Vector3(0, 4.6, 7.2), Vector3(46.0, 0.24, 6.2), terracotta, false)
	for px: float in [-18.0, -9.0, 0.0, 9.0, 18.0]:
		_add_box("CanopyPillar_%d" % int(px), Vector3(px, 2.5, 7.2), Vector3(0.32, 4.1, 0.32), JMats.mat_janaki_white, true)

	# Waiting Area Benches
	for bx: float in [-13.5, -4.5, 4.5, 13.5]:
		_add_box("Bench_%d" % int(bx), Vector3(bx, 0.90, 5.6), Vector3(2.4, 0.45, 0.65), JMats.mat_wood, true)

	# 3 Lightweight Night Platform Lights
	for lx: float in [-14.0, 0.0, 14.0]:
		var l := OmniLight3D.new()
		l.position = Vector3(lx, 4.1, 7.2)
		l.light_color = Color(1.0, 0.90, 0.72)
		l.light_energy = 2.0
		l.omni_range = 18.0
		l.shadow_enabled = false
		l.visible = false
		add_child(l)
		_platform_lights.append(l)

func set_night_mode(is_night: bool) -> void:
	for l: OmniLight3D in _platform_lights:
		l.visible = is_night

func set_rain_wetness(is_raining: bool) -> void:
	if _platform_mat:
		_platform_mat.roughness = 0.38 if is_raining else 0.85

func update_clock(time_hours: float) -> void:
	if _clock_hand:
		_clock_hand.rotation.z = -time_hours * (TAU / 12.0)

func _add_box(bname: String, pos: Vector3, sz: Vector3, mat: Material, with_col: bool, no_shadow: bool = false) -> void:
	if with_col:
		var sb := StaticBody3D.new()
		sb.name = bname
		sb.position = pos
		add_child(sb)
		var mi := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = sz
		mi.mesh = b
		mi.material_override = mat
		if no_shadow:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
		if no_shadow:
			mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mi)
