@tool
class_name Idle
extends ActionLeaf

func tick(actor, blackboard):
	var delta = get_physics_process_delta_time()
	actor.idle(delta)
	return SUCCESS
