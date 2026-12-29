@tool
class_name FaceTarget
extends ActionLeaf

enum Targets {PLAYER, WORK_STATION, IDLE_STATION, POS_Z}

@export var detection_range : float = 2.0
@export var target : Targets

@export var target_node : Node3D

var player : Player
var face_at

func before_run(actor, blackboard) -> void:
	if Global.level:
		player = Global.level.player
	if target_node:
		face_at = target_node
	else:
		match target:
			Targets.PLAYER:
				face_at = player.global_position
			Targets.WORK_STATION:
				face_at = actor.work_station.global_position
			Targets.IDLE_STATION:
				face_at = actor.idle_station.global_position
			Targets.POS_Z:
				face_at = actor.global_position + Vector3(0, 0, 1000)
	actor.face_target(face_at)

func tick(actor, blackboard) -> int:
	return SUCCESS
