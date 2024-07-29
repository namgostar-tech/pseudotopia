class_name Lamp
extends Interactable

@onready var mesh = $MeshInstance3D
@onready var light = $OmniLight3D

var on : bool = false

func interact():
	super.interact()
	toggle_light()

func toggle_light():
	on = !on
	light.visible = on

func turn_on():
	on = true
	light.visible = true

func turn_off():
	on = false
	light.visible = false
