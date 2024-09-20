class_name IsPlayerInRange
extends ConditionLeaf

@export var detection_range : float

func tick(actor, blackboard):
	if actor.global_position.distance_to(get_tree().current_scene.player.global_position) < detection_range:
		return SUCCESS
	return FAILURE
