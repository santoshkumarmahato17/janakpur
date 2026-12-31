extends Node3D
## Reusable 2-axis intersection traffic signal (EW vs NS) with RED, YELLOW, GREEN states
## and an Area3D occupancy zone so vehicles do not enter an occupied intersection.

enum SignalState { GREEN, YELLOW, RED }

@export var green_duration: float = 7.0
@export var yellow_duration: float = 2.0

@onready var ew_red: MeshInstance3D = $PoleEW/RedLight
@onready var ew_yellow: MeshInstance3D = $PoleEW/YellowLight
@onready var ew_green: MeshInstance3D = $PoleEW/GreenLight
@onready var ns_red: MeshInstance3D = $PoleNS/RedLight
@onready var ns_yellow: MeshInstance3D = $PoleNS/YellowLight
@onready var ns_green: MeshInstance3D = $PoleNS/GreenLight
@onready var occupancy_area: Area3D = $OccupancyArea

var ew_state: SignalState = SignalState.GREEN
var ns_state: SignalState = SignalState.RED
var _phase: int = 0 # 0=EW Green, 1=EW Yellow, 2=NS Green, 3=NS Yellow
var _timer: float = 0.0
var _vehicles_inside: Array[Node3D] = []

func _ready() -> void:
	occupancy_area.body_entered.connect(_on_body_entered)
	occupancy_area.body_exited.connect(_on_body_exited)
	_apply_phase(0)

func _process(delta: float) -> void:
	_timer += delta
	match _phase:
		0:
			if _timer >= green_duration:
				_apply_phase(1)
		1:
			if _timer >= yellow_duration:
				_apply_phase(2)
		2:
			if _timer >= green_duration:
				_apply_phase(3)
		3:
			if _timer >= yellow_duration:
				_apply_phase(0)

func _apply_phase(new_phase: int) -> void:
	_phase = new_phase
	_timer = 0.0
	match _phase:
		0:
			ew_state = SignalState.GREEN
			ns_state = SignalState.RED
		1:
			ew_state = SignalState.YELLOW
			ns_state = SignalState.RED
		2:
			ew_state = SignalState.RED
			ns_state = SignalState.GREEN
		3:
			ew_state = SignalState.RED
			ns_state = SignalState.YELLOW
	_update_visuals()

func _update_visuals() -> void:
	_set_light(ew_red, ew_state == SignalState.RED, Color(1, 0.12, 0.12))
	_set_light(ew_yellow, ew_state == SignalState.YELLOW, Color(1, 0.85, 0.1))
	_set_light(ew_green, ew_state == SignalState.GREEN, Color(0.15, 0.95, 0.25))

	_set_light(ns_red, ns_state == SignalState.RED, Color(1, 0.12, 0.12))
	_set_light(ns_yellow, ns_state == SignalState.YELLOW, Color(1, 0.85, 0.1))
	_set_light(ns_green, ns_state == SignalState.GREEN, Color(0.15, 0.95, 0.25))

func _set_light(mesh: MeshInstance3D, active: bool, col: Color) -> void:
	if mesh and mesh.material_override is StandardMaterial3D:
		var m := mesh.material_override as StandardMaterial3D
		m.albedo_color = col if active else Color(0.18, 0.18, 0.18)
		m.emission_enabled = active
		m.emission = col

func get_state_for_direction(dir: Vector3) -> SignalState:
	if absf(dir.x) >= absf(dir.z):
		return ew_state
	return ns_state

func is_intersection_occupied(excluding_body: Node3D = null) -> bool:
	for v: Node3D in _vehicles_inside:
		if is_instance_valid(v) and v != excluding_body:
			return true
	return false

func _on_body_entered(body: Node3D) -> void:
	if not (body in _vehicles_inside):
		_vehicles_inside.append(body)

func _on_body_exited(body: Node3D) -> void:
	_vehicles_inside.erase(body)
