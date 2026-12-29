@tool
class_name Work
extends ActionLeaf

func tick(actor, blackboard) -> int:
	var delta = get_physics_process_delta_time()
	actor.work(delta)
	return SUCCESS
