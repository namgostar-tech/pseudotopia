class_name ItemViewer
extends SubViewportContainer

@export var fov_curve : Curve

@onready var item_holder: ItemHolder = $SubViewport/ItemHolder
@onready var camera_3d: Camera3D = $SubViewport/Camera3D

func _ready() -> void:
	if fov_curve:
		calculate_new_fov()

func calculate_new_fov(target_node: Node = null) -> void:
	if camera_3d == null:
		return
	var target : Node = target_node
	if target == null and item_holder and item_holder.get_child_count() > 0:
		target = item_holder.get_child(0)
	if target == null or not is_instance_valid(target) or target.is_queued_for_deletion():
		return
	var mesh : MeshInstance3D
	if target is MeshInstance3D:
		mesh = target
	elif "mesh" in target and target.mesh:
		mesh = target.mesh
	if mesh == null or not mesh.is_inside_tree():
		return
	var mesh_aabb : AABB = mesh.get_aabb() * mesh.global_transform
	var mesh_aabb_height : float = mesh_aabb.size.y
	var mesh_aabb_width : float = mesh_aabb.size.x
	if mesh_aabb_height > mesh_aabb_width:
		camera_3d.fov = fov_curve.sample(mesh_aabb_height)
	else:
		camera_3d.fov = fov_curve.sample(mesh_aabb_height)

func _on_item_holder_child_entered_tree(node: Node) -> void:
	if fov_curve:
		if node.is_node_ready():
			calculate_new_fov.call_deferred(node)
		else:
			node.ready.connect(calculate_new_fov.bind(node), CONNECT_ONE_SHOT)
