class_name LaunchPad
extends Interactable

@export_file var to_scene
@export var ENTER_AREA : Area3D

var can_enter : bool = false

func _ready():
	super._ready()
	if ENTER_AREA.has_overlapping_bodies():
		can_enter = false
	ENTER_AREA.body_entered.connect(entered)
	ENTER_AREA.body_exited.connect(exited)

func interact():
	super.interact()
	PLAYER.close_eyes()
	await get_tree().create_timer(1).timeout
	get_tree().change_scene_to_file(to_scene)

func entered(body):
	if body == PLAYER and can_enter:
		interact()

func exited(body):
	can_enter = true
