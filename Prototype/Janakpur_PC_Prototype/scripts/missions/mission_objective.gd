extends RefCounted
## Reusable objective definition for Janakpur Open World missions.
## Supports NPC talk, item collection, travel, delivery, vehicle, timed, and police objectives.

enum ObjectiveType {
	TALK_TO_NPC,
	COLLECT_ITEM,
	GO_TO_LOCATION,
	DELIVER_TO_NPC,
	VEHICLE_DELIVERY,
	TIMED_CHALLENGE,
	POLICE_EVENT
}

var objective_id: String = ""
var description: String = ""
var objective_type: ObjectiveType = ObjectiveType.GO_TO_LOCATION
var target_npc_name: String = ""
var target_position: Vector3 = Vector3.ZERO
var target_node: Node3D = null
var trigger_radius: float = 3.0
var required_count: int = 1
var current_count: int = 0
var is_completed: bool = false
var time_limit_seconds: float = 0.0

func _init(
		id_str: String = "",
		desc: String = "",
		o_type: ObjectiveType = ObjectiveType.GO_TO_LOCATION,
		pos: Vector3 = Vector3.ZERO,
		radius: float = 3.0,
		npc_name: String = "",
		req_count: int = 1,
		time_lim: float = 0.0
	) -> void:
	objective_id = id_str
	description = desc
	objective_type = o_type
	target_position = pos
	trigger_radius = radius
	target_npc_name = npc_name
	required_count = maxi(1, req_count)
	time_limit_seconds = time_lim

func reset() -> void:
	current_count = 0
	is_completed = false

func get_effective_position() -> Vector3:
	if target_node and is_instance_valid(target_node):
		return target_node.global_position
	return target_position

func get_progress_text() -> String:
	return "%d/%d" % [current_count, required_count]
