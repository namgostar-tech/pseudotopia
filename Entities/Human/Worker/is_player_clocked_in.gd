@tool
extends ConditionLeaf

@onready var worker: Worker = $"../../.."

func tick(actor: Node, blackboard: Blackboard) -> int:
	if worker and !worker.worker_identity.clocked_in:
		return worker.get_index() == 0 and get_tree().current_scene.ready_to_check_in_employees
	return true
