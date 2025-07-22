extends ConditionLeaf

@export var worker : Worker

func tick(actor: Node, blackboard: Blackboard) -> int:
	if worker:
		return worker.worker_identity.clocked_in
	return get_tree().current_scene.ready_to_check_in_employees
