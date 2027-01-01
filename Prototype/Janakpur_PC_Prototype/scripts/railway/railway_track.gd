extends Node3D
## Efficient Instanced Railway Track System along z = -235.0 (Phase 26).
## Uses MultiMeshInstance3D for sleepers, shared materials, and lightweight collision.

const TRACK_Z: float = -235.0
const TRACK_MIN_X: float = -330.0
const TRACK_MAX_X: float = 330.0
const RAIL_HALF_GAUGE: float = 0.84

var ballast_mat: StandardMaterial3D
var rail_mat: StandardMaterial3D
var sleeper_mat: StandardMaterial3D

func _ready() -> void:
	_init_materials()
	_build_track()

func _init_materials() -> void:
	ballast_mat = StandardMaterial3D.new()
	ballast_mat.albedo_color = Color(0.36, 0.34, 0.32)
	ballast_mat.roughness = 0.92

	rail_mat = StandardMaterial3D.new()
	rail_mat.albedo_color = Color(0.62, 0.64, 0.68)
	rail_mat.metallic = 0.85
	rail_mat.roughness = 0.28

	sleeper_mat = StandardMaterial3D.new()
	sleeper_mat.albedo_color = Color(0.28, 0.21, 0.16)
	sleeper_mat.roughness = 0.88

func set_rain_wetness(is_raining: bool) -> void:
	if ballast_mat:
		ballast_mat.roughness = 0.48 if is_raining else 0.92
	if rail_mat:
		rail_mat.roughness = 0.14 if is_raining else 0.28

func _build_track() -> void:
	var length: float = TRACK_MAX_X - TRACK_MIN_X
	var cx: float = (TRACK_MIN_X + TRACK_MAX_X) * 0.5

	# Ballast bed with StaticBody3D collision
	var sb := StaticBody3D.new()
	sb.name = "TrackBedCollision"
	sb.position = Vector3(cx, 0.04, TRACK_Z)
	add_child(sb)

	var mi_ballast := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(length, 0.12, 4.4)
	mi_ballast.mesh = bm
	mi_ballast.material_override = ballast_mat
	mi_ballast.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sb.add_child(mi_ballast)

	var col := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(length, 0.12, 4.4)
	col.shape = bs
	sb.add_child(col)

	# Two steel rails
	for sz in [-RAIL_HALF_GAUGE, RAIL_HALF_GAUGE]:
		var rail_mi := MeshInstance3D.new()
		rail_mi.name = "SteelRail_%s" % ("N" if sz < 0.0 else "S")
		var rm := BoxMesh.new()
		rm.size = Vector3(length, 0.14, 0.11)
		rail_mi.mesh = rm
		rail_mi.material_override = rail_mat
		rail_mi.position = Vector3(cx, 0.17, TRACK_Z + sz)
		rail_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(rail_mi)

	# Instanced sleepers via MultiMeshInstance3D
	var sleeper_xs: Array[float] = []
	var x: float = TRACK_MIN_X + 1.0
	while x <= TRACK_MAX_X - 1.0:
		sleeper_xs.append(x)
		x += 0.95

	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.instance_count = sleeper_xs.size()
	var smesh := BoxMesh.new()
	smesh.size = Vector3(0.28, 0.10, 2.55)
	mm.mesh = smesh
	for i in sleeper_xs.size():
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(sleeper_xs[i], 0.11, TRACK_Z)))

	var mmi := MultiMeshInstance3D.new()
	mmi.name = "SleepersMultiMesh"
	mmi.multimesh = mm
	mmi.material_override = sleeper_mat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mmi.visibility_range_end = 260.0
	add_child(mmi)

	# Road-level crossing deck at MainAvenue_NS (x = 0)
	var deck_mi := MeshInstance3D.new()
	deck_mi.name = "CrossingRoadDeck"
	var dm := BoxMesh.new()
	dm.size = Vector3(14.5, 0.13, 4.6)
	deck_mi.mesh = dm
	deck_mi.material_override = ballast_mat
	deck_mi.position = Vector3(0.0, 0.055, TRACK_Z)
	deck_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(deck_mi)

	# Trackside signal posts & kilometer markers
	var post_mat := StandardMaterial3D.new()
	post_mat.albedo_color = Color(0.85, 0.85, 0.82)
	var sig_red := StandardMaterial3D.new()
	sig_red.albedo_color = Color(0.95, 0.25, 0.20)
	sig_red.emission_enabled = true
	sig_red.emission = Color(0.95, 0.25, 0.20)
	sig_red.emission_energy_multiplier = 0.8
	var sig_green := StandardMaterial3D.new()
	sig_green.albedo_color = Color(0.22, 0.90, 0.35)
	sig_green.emission_enabled = true
	sig_green.emission = Color(0.22, 0.90, 0.35)
	sig_green.emission_energy_multiplier = 0.8

	for px: float in [-240.0, -60.0, 60.0, 175.0, 260.0]:
		var post := MeshInstance3D.new()
		var pm := CylinderMesh.new()
		pm.top_radius = 0.08
		pm.bottom_radius = 0.10
		pm.height = 3.6
		post.mesh = pm
		post.material_override = post_mat
		post.position = Vector3(px, 1.8, TRACK_Z + 2.8)
		post.visibility_range_end = 180.0
		add_child(post)

		var lamp := MeshInstance3D.new()
		var lm := SphereMesh.new()
		lm.radius = 0.18
		lm.height = 0.36
		lamp.mesh = lm
		lamp.material_override = sig_green if px >= 0.0 else sig_red
		lamp.position = Vector3(px, 3.45, TRACK_Z + 2.8)
		lamp.visibility_range_end = 180.0
		add_child(lamp)
