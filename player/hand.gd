class_name Hand
extends Node3D

@export var size_curve : Curve

func _process(delta) -> void:
	calculate_new_size()

func calculate_new_size() -> void:
	var mesh : MeshInstance3D
	var mesh_aabb : AABB
	var mesh_aabb_height : float
	var mesh_aabb_width : float
	if get_child_count() > 0 and get_child(0).mesh and get_child(0) is not Phone:
		mesh = get_child(0).mesh
		mesh_aabb = mesh.get_aabb()
		mesh_aabb_height = mesh_aabb.size.y
		mesh_aabb_width = mesh_aabb.size.x
		if mesh_aabb_height > mesh_aabb_width:
			mesh.scale = Vector3.ONE * size_curve.sample(mesh_aabb_height)
		else:
			mesh.scale = Vector3.ONE * size_curve.sample(mesh_aabb_height)
