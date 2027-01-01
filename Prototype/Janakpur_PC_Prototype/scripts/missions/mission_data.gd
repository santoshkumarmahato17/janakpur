extends RefCounted
## Reusable mission definition and state container for Janakpur Open World.

const MissionObjective := preload("res://scripts/missions/mission_objective.gd")

enum MissionStatus {
	LOCKED,
	AVAILABLE,
	ACTIVE,
	COMPLETED,
	FAILED,
	CANCELLED
}

var mission_id: String = ""
var title: String = ""
var description: String = ""
var giver_npc_name: String = ""
var offer_dialogue: String = ""
var reward_score: int = 100
var reward_label: String = ""
var area_center: Vector3 = Vector3.ZERO
var max_area_radius: float = 0.0
var objectives: Array[MissionObjective] = []
var status: MissionStatus = MissionStatus.AVAILABLE
var completion_count: int = 0
var reward_granted: bool = false

func reset_for_restart() -> void:
	status = MissionStatus.AVAILABLE
	reward_granted = false
	for obj: MissionObjective in objectives:
		obj.reset()
