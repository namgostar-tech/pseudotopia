class_name Walk
extends ActionLeaf

@export var detection_range : float = 2.0

var player : Player

func before_run(actor, blackboard):
	player = get_tree().current_scene.player

func tick(actor, blackboard):
	var delta = get_physics_process_delta_time()
	actor.walk_to(player, delta)
	if actor.global_position.distance_to(player.global_position) < detection_range:
		return SUCCESS
	return RUNNING
