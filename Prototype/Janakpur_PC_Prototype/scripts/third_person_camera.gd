extends Node3D
## Modular third-person camera rig with smooth follow, mouse orbit,
## adjustable distance/height/sensitivity, and building collision avoidance.

@export_group("Camera Settings")
@export var mouse_sensitivity: float = 0.0025
@export var camera_distance: float = 5.5
@export var min_distance: float = 2.5
@export var max_distance: float = 10.0
@export var zoom_step: float = 0.5
@export var camera_height: float = 1.4
@export var follow_smoothness: float = 14.0
@export var rotation_smoothness: float = 18.0
@export var min_pitch_deg: float = -45.0
@export var max_pitch_deg: float = 35.0

@onready var spring_arm: SpringArm3D = $SpringArm3D
@onready var camera: Camera3D = $SpringArm3D/Camera3D

var _target_yaw: float = 0.0
var _target_pitch: float = deg_to_rad(-15.0)
var _current_distance: float = 5.5
var _indoor_mode: bool = false
var _indoor_distance: float = 2.2

func _ready() -> void:
	_current_distance = clamp(camera_distance, min_distance, max_distance)
	spring_arm.spring_length = _current_distance
	position.y = camera_height
	_target_yaw = rotation.y
	_target_pitch = spring_arm.rotation.x

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_target_yaw -= event.relative.x * mouse_sensitivity
		_target_pitch -= event.relative.y * mouse_sensitivity
		_target_pitch = clamp(_target_pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			set_camera_distance(_current_distance - zoom_step)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			set_camera_distance(_current_distance + zoom_step)

func _physics_process(delta: float) -> void:
	var rot_weight := clampf(rotation_smoothness * delta, 0.0, 1.0)
	rotation.y = lerp_angle(rotation.y, _target_yaw, rot_weight)
	spring_arm.rotation.x = lerp_angle(spring_arm.rotation.x, _target_pitch, rot_weight)

	var dist_weight := clampf(follow_smoothness * delta, 0.0, 1.0)
	position.y = lerpf(position.y, camera_height, dist_weight)
	var target_dist := _indoor_distance if _indoor_mode else _current_distance
	spring_arm.spring_length = lerpf(spring_arm.spring_length, target_dist, dist_weight)

func set_camera_distance(new_distance: float) -> void:
	_current_distance = clamp(new_distance, min_distance, max_distance)

func set_indoor_mode(enabled: bool, indoor_dist: float = 2.2, snap_yaw: float = INF) -> void:
	_indoor_mode = enabled
	_indoor_distance = clampf(indoor_dist, 1.5, min_distance)
	if snap_yaw != INF:
		_target_yaw = snap_yaw
		rotation.y = snap_yaw
	if spring_arm:
		spring_arm.spring_length = _indoor_distance if enabled else _current_distance

func set_camera_height(new_height: float) -> void:
	camera_height = clamp(new_height, 0.5, 3.5)

func rotate_camera_by(yaw_delta_rad: float, pitch_delta_rad: float) -> void:
	_target_yaw += yaw_delta_rad
	_target_pitch = clamp(_target_pitch + pitch_delta_rad, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))

func get_horizontal_basis() -> Basis:
	return Basis(Vector3.UP, rotation.y)
