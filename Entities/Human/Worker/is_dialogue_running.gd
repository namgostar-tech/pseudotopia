extends ConditionLeaf

func tick(actor: Node, blackboard: Blackboard) -> int:
	if Dialogic.current_timeline:
		return SUCCESS
	else:
		return FAILURE
