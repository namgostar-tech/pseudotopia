@tool
class_name LookAtPlayer
extends ActionLeaf

var player : Player

func before_run(actor, blackboard):
	player = get_tree().current_scene.player

func tick(actor, blackboard):
	var delta = get_physics_process_delta_time()
	actor.look_at_target(player.CAMERA_CONTROLLER, delta)
	return SUCCESS
