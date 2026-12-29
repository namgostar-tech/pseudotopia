@tool
extends ActionLeaf

func tick(actor: Node, blackboard: Blackboard) -> int:
	actor.slopping = actor.will_be_slopping
	return SUCCESS
