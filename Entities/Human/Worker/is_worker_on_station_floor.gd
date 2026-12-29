@tool
extends ConditionLeaf

func tick(actor: Node, blackboard: Blackboard) -> int:
	if actor.worker_identity and actor.worker_identity.on_station_floor:
		return SUCCESS
	return FAILURE
