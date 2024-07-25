class_name Operable
extends Interactable

@export var LOOK_FROM : Node3D

func interact():
	super.interact()
	if !(Global.player.STATE_MACHINE.CURRENT_STATE is CrouchingPlayerState) and \
	!(Global.player.STATE_MACHINE.CURRENT_STATE is ClimbingPlayerState) and \
	!(Global.player.STATE_MACHINE.CURRENT_STATE is JumpingPlayerState)  and \
	!(Global.player.STATE_MACHINE.CURRENT_STATE is OperatingPlayerState):
		Global.player.STATE_MACHINE.on_child_transition("OperatingPlayerState", self)
	pass
