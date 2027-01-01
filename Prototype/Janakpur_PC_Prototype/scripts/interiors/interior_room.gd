extends Node3D
## Reusable Interior Room Shell Builder (Floor, Ceiling, Collision Walls, Partitions).

const Furniture := preload("res://scripts/interiors/interior_furniture.gd")

static func build_shell(parent: Node3D, size: Vector3, floor_mat: Material, wall_mat: Material, ceil_mat: Material) -> void:
	var w := size.x
	var h := size.y
	var d := size.z
	# Floor & Ceiling
	Furniture.add_box(parent, Vector3(0, -0.1, 0), Vector3(w, 0.2, d), floor_mat, true)
	Furniture.add_box(parent, Vector3(0, h + 0.1, 0), Vector3(w, 0.2, d), ceil_mat, true)
	# 4 Outer Walls
	Furniture.add_box(parent, Vector3(-w * 0.5 - 0.1, h * 0.5, 0), Vector3(0.2, h, d), wall_mat, true)
	Furniture.add_box(parent, Vector3(w * 0.5 + 0.1, h * 0.5, 0), Vector3(0.2, h, d), wall_mat, true)
	Furniture.add_box(parent, Vector3(0, h * 0.5, -d * 0.5 - 0.1), Vector3(w, h, 0.2), wall_mat, true)
	Furniture.add_box(parent, Vector3(0, h * 0.5, d * 0.5 + 0.1), Vector3(w, h, 0.2), wall_mat, true)

static func add_partition_with_doorway(parent: Node3D, z_pos: float, total_w: float, wall_h: float, door_x: float, wall_mat: Material) -> void:
	var door_w := 2.0
	var left_w := (door_x - door_w * 0.5) - (-total_w * 0.5)
	var right_w := (total_w * 0.5) - (door_x + door_w * 0.5)
	if left_w > 0.2:
		Furniture.add_box(parent, Vector3(-total_w * 0.5 + left_w * 0.5, wall_h * 0.5, z_pos), Vector3(left_w, wall_h, 0.18), wall_mat, true)
	if right_w > 0.2:
		Furniture.add_box(parent, Vector3(total_w * 0.5 - right_w * 0.5, wall_h * 0.5, z_pos), Vector3(right_w, wall_h, 0.18), wall_mat, true)
	Furniture.add_box(parent, Vector3(door_x, wall_h - 0.5, z_pos), Vector3(door_w, 1.0, 0.18), wall_mat, true)
