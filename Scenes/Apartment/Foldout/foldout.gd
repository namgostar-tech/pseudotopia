class_name Foldout
extends Operable

func _ready() -> void:
	super._ready()
	exited.connect(wake_up_complete)

func wake_up_complete():
	TaskManager.complete_task("wake_up")
