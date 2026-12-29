class_name Climbable
extends Interactable

@export var PATH : Path3D
@export var PATH_FOLLOW : PathFollow3D
@export var ENTER_AREA : Area3D

func _ready() -> void:
	super._ready()
	ENTER_AREA.body_entered.connect(entered)

func interact() -> void:
	super.interact()
	if not (Global.level and Global.level.player):
		return
	var state_machine := Global.level.player.STATE_MACHINE
	if !(state_machine.CURRENT_STATE is CrouchingPlayerState) and \
	!(state_machine.CURRENT_STATE is ClimbingPlayerState):
		state_machine.on_child_transition("ClimbingPlayerState", {"ladder" : self})
	pass

func entered(body) -> void:
	if body == PLAYER:
		interact()
