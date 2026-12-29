@tool
extends ActionLeaf

@export var door : Door

func tick(actor: Node, blackboard: Blackboard) -> int:
	actor.play_animation("interact")
	if !door.open:
		door.toggle_door()
	return SUCCESS
