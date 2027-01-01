extends RefCounted
## Lightweight data container for a Janakpur World Map marker.

enum MarkerType {
	LANDMARK,
	POND,
	POLICE,
	DISTRICT,
	MISSION,
	WAYPOINT,
	PLAYER
}

var id: String = ""
var label: String = ""
var world_pos: Vector3 = Vector3.ZERO
var marker_type: MarkerType = MarkerType.LANDMARK
var color: Color = Color.WHITE

func _init(
		m_id: String = "",
		m_label: String = "",
		pos: Vector3 = Vector3.ZERO,
		m_type: MarkerType = MarkerType.LANDMARK,
		col: Color = Color.WHITE
	) -> void:
	id = m_id
	label = m_label
	world_pos = pos
	marker_type = m_type
	color = col
