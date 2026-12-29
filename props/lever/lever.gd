class_name Lever
extends Interactable

@export var enabled : bool = false

@export var can_only_be_enabled : bool = false
@export var can_only_be_disabled : bool = false

@onready var switch: MeshInstance3D = $Switch
@onready var sound: AudioStreamPlayer3D = $Sound

signal flipped_switch(enabled)

func _ready() -> void:
	super._ready()
	if enabled:
		switch.rotation_degrees.x = 0
	else:
		switch.rotation_degrees.x = 180

func interact() -> void:
	super.interact()
	if !enabled and !can_only_be_disabled:
		enabled = true
		flip_switch()
	elif enabled and !can_only_be_enabled:
		enabled = false
		flip_switch()

func flip_switch() -> void:
	var tween = get_tree().create_tween()
	flipped_switch.emit(enabled)
	sound.play()
	if enabled:
		tween.tween_property(switch, "rotation_degrees:x", 0, 0.3)
	else:
		tween.tween_property(switch, "rotation_degrees:x", 180, 0.3)
