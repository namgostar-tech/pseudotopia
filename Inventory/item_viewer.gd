class_name ItemViewer
extends SubViewportContainer

@export var fov_curve : Curve

@onready var item_holder: ItemHolder = $SubViewport/ItemHolder
@onready var camera_3d: Camera3D = $SubViewport/Camera3D

func _ready():
	if fov_curve:
		calculate_new_fov()

func calculate_new_fov():
	var mesh : MeshInstance3D
	var mesh_aabb : AABB
	var mesh_aabb_height : float
	var mesh_aabb_width : float
	if item_holder and item_holder.get_child_count() > 0 and item_holder.get_child(0).mesh:
		if item_holder.get_child(0) is MeshInstance3D:
			mesh = item_holder.get_child(0)
		else:
			mesh = item_holder.get_child(0).mesh
		mesh_aabb = mesh.get_aabb() * mesh.global_transform
		mesh_aabb_height = mesh_aabb.size.y
		mesh_aabb_width = mesh_aabb.size.x
		if mesh_aabb_height > mesh_aabb_width:
			camera_3d.fov = fov_curve.sample(mesh_aabb_height)
		else:
			camera_3d.fov = fov_curve.sample(mesh_aabb_height)

func _on_item_holder_child_entered_tree(node: Node) -> void:
	if fov_curve:
		calculate_new_fov()
