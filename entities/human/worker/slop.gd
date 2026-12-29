@tool
extends ActionLeaf

func tick(actor, blackboard):
	var delta = get_physics_process_delta_time()
	actor.slop(delta)
	return SUCCESS
