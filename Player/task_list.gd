class_name Notification
extends PanelContainer

@onready var title: Label = $VBoxContainer/Title
@onready var description: Label = $VBoxContainer/Description

func _ready() -> void:
	TaskManager.task_completed.connect(task_notify)
	hide()
	await get_tree().create_timer(0.7).timeout
	size = Vector2(147, 38)

func notify(title_text, description_text, duration = 3, size_y = 38, size_x = 147):
	title.text = title_text
	description.text = description_text
	size = Vector2(size_x, size_y)
	position.y = size.y * scale.y * -1
	modulate = Color(1.0, 1.0, 1.0, 0.0)
	show()
	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_parallel(true)
	tween.tween_property(self, "position:y", 0, 1)
	tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1)
	await get_tree().create_timer(duration + 1.0).timeout
	var tween2 = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_parallel(true)
	tween2.tween_property(self, "position:y", size.y * scale.y * -1, 1)
	tween2.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1)
	await get_tree().create_timer(1.0).timeout
	hide()
	
func task_notify(task_instance_id = 0, correct = true):
	var first_incomplete = TaskManager.get_first_incomplete_task()
	if first_incomplete:
		notify(first_incomplete["name"], first_incomplete["description"])
