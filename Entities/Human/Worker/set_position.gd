@tool
class_name SetPosition
extends ActionLeaf

@export var position_node : Node3D

func tick(actor: Node, blackboard: Blackboard) -> int:
	actor.global_position = position_node.global_position
	return SUCCESS
