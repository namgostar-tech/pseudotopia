@tool
extends ConditionLeaf

func tick(actor: Node, blackboard: Blackboard) -> int:
	if actor.slopping:
		return SUCCESS
	return FAILURE
