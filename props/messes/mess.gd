class_name Mess
extends Node3D

@export var current_floor : int = 0
@export var worker_mess : bool = false

func _ready() -> void:
	for child in get_children():
		if child is Drop or Puddle:
			child.current_floor = current_floor

func _process(delta: float) -> void:
	if get_child_count() == 0:
		var data_center := Global.level as DataCenter
		if data_center:
			data_center.mess_cleaned.emit(self)
		queue_free()
