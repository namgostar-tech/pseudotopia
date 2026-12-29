@tool
extends ActionLeaf

func tick(actor: Node, blackboard: Blackboard) -> int:
	if actor.worker_identity:
		actor.worker_identity.on_station_floor = true
	return SUCCESS
