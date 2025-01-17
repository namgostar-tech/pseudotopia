class_name Walk
extends ActionLeaf

enum Targets {PLAYER, WORK_STATION, IDLE_STATION}

@export var detection_range : float = 2.0
@export var target : Targets
@export var face_player_after : bool = false

var player : Player
var walk_to

func before_run(actor, blackboard):
	player = get_tree().current_scene.player
	match target:
		Targets.PLAYER:
			walk_to = player
		Targets.WORK_STATION:
			walk_to = actor.work_station
		Targets.IDLE_STATION:
			walk_to = actor.idle_station

func tick(actor, blackboard):
	var delta = get_physics_process_delta_time()
	actor.walk_to(walk_to, delta)
	if actor.global_position.distance_to(walk_to.global_position) < detection_range:
		return SUCCESS
	return RUNNING

func after_run(actor, blackboard):
	if face_player_after:
		actor.face_target(player)
