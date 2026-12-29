@tool
class_name IsEntityInState
extends ConditionLeaf

@export var state : int = 0

func tick(actor, blackboard) -> int:
	if actor.state == state:
		return SUCCESS
	return FAILURE
