class_name DarkRoom
extends Area3D

@export var possible_mess_transforms : Array[Vector4]

var modified_visuals: Dictionary = {}

func _ready() -> void:
	for child in get_children():
		process_node_recursively(child)

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func process_node_recursively(node: Node) -> void:
	if node is Node3D:
		if node is VisualInstance3D and not is_descendant_of_player(node):
			if not modified_visuals.has(node):
				# Save original layers before changing
				modified_visuals[node] = node.layers
				node.layers = 1 << 2  # Only Layer 2

	for grandchild in node.get_children():
		process_node_recursively(grandchild)

func _on_body_entered(body: Node) -> void:
	process_node_recursively(body)

func _on_body_exited(body: Node) -> void:
	restore_layers_recursively(body)

func restore_layers_recursively(node: Node) -> void:
	if node is Node3D:
		if node is VisualInstance3D and modified_visuals.has(node):
			node.layers = modified_visuals[node]
			modified_visuals.erase(node)

	for child in node.get_children():
		restore_layers_recursively(child)

func is_descendant_of_player(node: Node) -> bool:
	while node:
		if node is Player:
			return true
		node = node.get_parent()
	return false
