class_name Operable
extends Interactable

@export var LOOK_FROM : Node3D

func interact():
	super.interact()
	if !(PLAYER.STATE_MACHINE.CURRENT_STATE is CrouchingPlayerState) and \
	!(PLAYER.STATE_MACHINE.CURRENT_STATE is ClimbingPlayerState) and \
	!(PLAYER.STATE_MACHINE.CURRENT_STATE is JumpingPlayerState)  and \
	!(PLAYER.STATE_MACHINE.CURRENT_STATE is OperatingPlayerState):
		PLAYER.STATE_MACHINE.on_child_transition("OperatingPlayerState", {"operable" : self})
	pass
