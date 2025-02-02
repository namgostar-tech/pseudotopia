class_name Walk
extends ActionLeaf

@export var detection_range : float = 0.5
@export var target : Node3D
@export var face_player_after : bool = false

var player : Player

func before_run(actor, blackboard):
	player = get_tree().current_scene.player
	
func tick(actor, blackboard):
	var delta = get_physics_process_delta_time()
	actor.walk_to(target, delta)
	if actor.global_position.distance_to(target.global_position) < detection_range:
		return SUCCESS
	return RUNNING

func after_run(actor, blackboard):
	if face_player_after:
		actor.face_target(player.CAMERA_CONTROLLER)
