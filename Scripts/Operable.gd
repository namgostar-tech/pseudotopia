class_name Operable
extends Interactable

@export var LOOK_FROM : Node3D
@export var custom_fov : float
@export var enter_duration : float = 0.5
@export var exit_duration : float = 0.5
@export var can_enter_menus : bool = false
@export var can_use_items : bool = false

@export var operating : bool = true

signal entering
signal entered
signal exiting
signal exited

func interact():
	super.interact()
	if operating and \
	!(PLAYER.STATE_MACHINE.CURRENT_STATE is CrouchingPlayerState) and \
	!(PLAYER.STATE_MACHINE.CURRENT_STATE is ClimbingPlayerState) and \
	!(PLAYER.STATE_MACHINE.CURRENT_STATE is JumpingPlayerState)  and \
	!(PLAYER.STATE_MACHINE.CURRENT_STATE is OperatingPlayerState):
		print(self)
		PLAYER.STATE_MACHINE.on_child_transition("OperatingPlayerState", 
		{"operable" : self,
		"enter_duration" : enter_duration, 
		"exit_duration" : exit_duration})
	pass
