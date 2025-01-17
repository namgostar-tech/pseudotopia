class_name ApplicationButton
extends Button

signal application_pressed

@export var application : PackedScene

func _on_pressed() -> void:
	application_pressed.emit(self)
