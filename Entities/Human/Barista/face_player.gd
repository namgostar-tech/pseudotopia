class_name FaceTarget
extends ActionLeaf

enum Targets {PLAYER, WORK_STATION, IDLE_STATION}

@export var detection_range : float = 2.0
@export var target : Targets

var player : Player
var face_at

func before_run(actor, blackboard):
	player = get_tree().current_scene.player
	match target:
		Targets.PLAYER:
			face_at = player
		Targets.WORK_STATION:
			face_at = actor.work_station
		Targets.IDLE_STATION:
			face_at = actor.idle_station
	actor.face_target(face_at)

func tick(actor, blackboard):
	return SUCCESS
