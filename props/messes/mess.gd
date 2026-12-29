class_name Mess
extends Node3D

@export var current_floor : int = 0
@export var worker_mess : bool = false

func _ready():
	for child in get_children():
		if child is Drop or Puddle:
			child.current_floor = current_floor

func _process(delta: float) -> void:
	if get_child_count() == 0:
		get_tree().current_scene.mess_cleaned.emit(self)
		queue_free()
