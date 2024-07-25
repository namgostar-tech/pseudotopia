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
