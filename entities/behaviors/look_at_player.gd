@tool
class_name LookAtPlayer
extends ActionLeaf

var player : Player

func before_run(actor, blackboard) -> void:
	if Global.level:
		player = Global.level.player

func tick(actor, blackboard) -> int:
	var delta = get_physics_process_delta_time()
	actor.look_at_target(player.CAMERA_CONTROLLER, delta)
	return SUCCESS
