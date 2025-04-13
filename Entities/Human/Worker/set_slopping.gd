extends ActionLeaf

func tick(actor: Node, blackboard: Blackboard) -> int:
	if randf() < 0.3:
		actor.slopping = true
	else:
		actor.slopping = false
	return SUCCESS
