extends Node3D
## Lightweight 3D objective marker & optional collectible prop.
## Depth-tested (never renders through buildings) and distance-culled for Compatibility renderer.

var _ring_mesh: MeshInstance3D
var _beacon_mesh: MeshInstance3D
var _package_prop: MeshInstance3D
var _ring_mat: StandardMaterial3D
var _beacon_mat: StandardMaterial3D
var _prop_mat: StandardMaterial3D
var _bob_time: float = 0.0
var _show_package: bool = false

func _ready() -> void:
	_build_visuals()
	set_marker_visible(false, false)

func _build_visuals() -> void:
	_ring_mat = StandardMaterial3D.new()
	_ring_mat.albedo_color = Color(0.98, 0.78, 0.14)
	_ring_mat.emission_enabled = true
	_ring_mat.emission = Color(1.0, 0.76, 0.12)
	_ring_mat.emission_energy_multiplier = 0.9
	_ring_mat.roughness = 0.4

	_beacon_mat = StandardMaterial3D.new()
	_beacon_mat.albedo_color = Color(1.0, 0.85, 0.22)
	_beacon_mat.emission_enabled = true
	_beacon_mat.emission = Color(1.0, 0.82, 0.18)
	_beacon_mat.emission_energy_multiplier = 1.1
	_beacon_mat.roughness = 0.3

	_prop_mat = StandardMaterial3D.new()
	_prop_mat.albedo_color = Color(0.68, 0.48, 0.26)
	_prop_mat.roughness = 0.75

	# Ground ring (depth-tested so buildings occlude it naturally)
	var ring_cyl := CylinderMesh.new()
	ring_cyl.top_radius = 1.05
	ring_cyl.bottom_radius = 1.15
	ring_cyl.height = 0.06
	ring_cyl.radial_segments = 16
	_ring_mesh = MeshInstance3D.new()
	_ring_mesh.name = "MarkerRing"
	_ring_mesh.mesh = ring_cyl
	_ring_mesh.material_override = _ring_mat
	_ring_mesh.position = Vector3(0, 0.05, 0)
	_ring_mesh.visibility_range_end = 180.0
	add_child(_ring_mesh)

	# Floating pointer diamond above target
	var prism := PrismMesh.new()
	prism.size = Vector3(0.45, 0.65, 0.45)
	_beacon_mesh = MeshInstance3D.new()
	_beacon_mesh.name = "MarkerBeacon"
	_beacon_mesh.mesh = prism
	_beacon_mesh.material_override = _beacon_mat
	_beacon_mesh.position = Vector3(0, 2.55, 0)
	_beacon_mesh.rotation.x = PI
	_beacon_mesh.visibility_range_end = 180.0
	add_child(_beacon_mesh)

	# Lightweight package prop (only visible during COLLECT_ITEM)
	var pkg_box := BoxMesh.new()
	pkg_box.size = Vector3(0.52, 0.36, 0.42)
	_package_prop = MeshInstance3D.new()
	_package_prop.name = "PackageProp"
	_package_prop.mesh = pkg_box
	_package_prop.material_override = _prop_mat
	_package_prop.position = Vector3(0, 0.26, 0)
	_package_prop.visibility_range_end = 140.0
	add_child(_package_prop)

func set_marker_visible(show_marker: bool, show_package: bool = false, is_npc_marker: bool = false) -> void:
	visible = show_marker
	_show_package = show_package
	set_process(show_marker)
	if _package_prop:
		_package_prop.visible = show_marker and show_package
	if _ring_mesh:
		_ring_mesh.visible = show_marker and not is_npc_marker
	if _beacon_mesh:
		_beacon_mesh.position.y = 2.45 if is_npc_marker else 1.55

func _process(delta: float) -> void:
	_bob_time += delta * 2.8
	if _beacon_mesh and _beacon_mesh.visible:
		_beacon_mesh.rotation.y += delta * 1.6
		_beacon_mesh.position.y += sin(_bob_time) * 0.004
