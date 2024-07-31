class_name Climbable
extends Interactable

@export var PATH : Path3D
@export var PATH_FOLLOW : PathFollow3D
@export var ENTER_AREA : Area3D

func _ready():
	super._ready()
	ENTER_AREA.body_entered.connect(entered)

func interact():
	super.interact()
	if !(get_tree().current_scene.player.STATE_MACHINE.CURRENT_STATE is CrouchingPlayerState) and \
	!(get_tree().current_scene.player.STATE_MACHINE.CURRENT_STATE is ClimbingPlayerState):
		get_tree().current_scene.player.STATE_MACHINE.on_child_transition("ClimbingPlayerState", {"ladder" : self})
	pass

func entered(body):
	if body == PLAYER:
		interact()
