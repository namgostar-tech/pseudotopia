@tool
extends ActionLeaf

@export var dialogue_string : String
@export var dialogue_variables : Dictionary

@export var success : bool = false

var is_timeline_ended : bool = false

func before_run(actor: Node, blackboard: Blackboard) -> void:
	if actor.worker_identity.worker_id:
		Dialogic.VAR.set_variable("worker_id", actor.worker_identity.worker_id)
	for var_string in dialogue_variables.keys():
		Dialogic.VAR.set_variable(var_string, dialogue_variables[var_string])
	Dialogic.start(dialogue_string)

func tick(actor: Node, blackboard: Blackboard) -> int:
	return RUNNING
