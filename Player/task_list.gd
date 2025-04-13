class_name Notification
extends PanelContainer

@onready var title: Label = $VBoxContainer/Title
@onready var description: Label = $VBoxContainer/Description
@onready var show_timer: Timer = $ShowTimer
@onready var hide_timer: Timer = $HideTimer

func _ready() -> void:
	TaskManager.task_completed.connect(task_notify)
	hide()
	await get_tree().create_timer(0.7).timeout
	size = Vector2(147, 38)

func notify(title_text, description_text, custom_data = "", duration = 3, size_y = 38, size_x = 147):
	title.text = title_text + str(custom_data)
	description.text = description_text
	size = Vector2(size_x, size_y)
	position.y = size.y * scale.y * -1
	modulate = Color(1.0, 1.0, 1.0, 0.0)
	show()
	var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_parallel(true)
	tween.tween_property(self, "position:y", 0, 1)
	tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1)
	show_timer.start(duration + 1.0)
	await show_timer.timeout
	var tween2 = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_parallel(true)
	tween2.tween_property(self, "position:y", size.y * scale.y * -1, 1)
	tween2.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1)
	hide_timer.start()
	await hide_timer.timeout
	hide()
	
func task_notify(task_instance_id = 0, correct = true):
	var first_incomplete = TaskManager.get_first_incomplete_task()
	print(first_incomplete)
	if first_incomplete and first_incomplete["name"] == "Check on Employee #":
		var worker_id_to_check = first_incomplete["worker_to_check"].worker_identity.worker_id
		notify(first_incomplete["name"], first_incomplete["description"], worker_id_to_check)
	elif first_incomplete:
		notify(first_incomplete["name"], first_incomplete["description"])
