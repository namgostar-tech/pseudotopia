@tool
extends ConditionLeaf

@onready var worker: Worker = $"../../.."

func tick(actor: Node, blackboard: Blackboard) -> int:
	if worker and !worker.worker_identity.clocked_in:
		var data_center := Global.level as DataCenter
		return worker.get_index() == 0 and data_center != null and data_center.ready_to_check_in_employees
	return true
