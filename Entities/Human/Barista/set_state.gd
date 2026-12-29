@tool
class_name SetState
extends ActionLeaf

@export var state : int = 0

func tick(actor, blackboard):
	actor.state = state
	return SUCCESS
