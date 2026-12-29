@tool
class_name IsInRange
extends ConditionLeaf

enum Targets {PLAYER, WORK_STATION, IDLE_STATION}

@export var detection_range : float = 0.1
@export var target : Targets
@export var target_node : Node3D

var player : Player
var walk_to

func before_run(actor, blackboard) -> void:
	if Global.level:
		player = Global.level.player
	match target:
		Targets.PLAYER:
			walk_to = player
		Targets.WORK_STATION:
			walk_to = actor.work_station
		Targets.IDLE_STATION:
			walk_to = actor.idle_station
	if target_node:
		walk_to = target_node

func tick(actor, blackboard) -> int:
	if actor.global_position.distance_to(walk_to.global_position) < detection_range:
		return SUCCESS
	return FAILURE
