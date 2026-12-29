class_name Lamp
extends Interactable

@onready var mesh = $MeshInstance3D
@onready var light = $OmniLight3D

var on : bool = false

func interact() -> void:
	super.interact()
	toggle_light()

func toggle_light() -> void:
	on = !on
	light.visible = on
	#get_tree().current_scene.reflection_probes.update_all_probes()

func turn_on() -> void:
	on = true
	light.visible = true
	#get_tree().current_scene.reflection_probes.update_all_probes()

func turn_off() -> void:
	on = false
	light.visible = false
	#get_tree().current_scene.reflection_probes.update_all_probes()
