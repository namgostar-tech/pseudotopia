class_name Notification
extends PanelContainer

const DEFAULT_SIZE := Vector2(662, 171)

@onready var title: Label = $VBoxContainer/Title
@onready var description: Label = $VBoxContainer/Description
@onready var show_timer: Timer = $ShowTimer
@onready var hide_timer: Timer = $HideTimer

var current_tween: Tween = null

func _ready() -> void:
	TaskManager.task_completed.connect(task_notify)
	hide()
	size = DEFAULT_SIZE

func notify(
	title_text: String,
	description_text: String,
	custom_data = "",
	duration: float = 6.0,
	size_y: float = 171.0,
	size_x: float = 662.0
) -> void:
	# --- PREVENT OVERLAP ISSUES ---
	if current_tween:
		current_tween.kill()
		current_tween = null
	show_timer.stop()
	hide_timer.stop()

	# --- RESET STATE ---
	var new_size := Vector2(size_x, size_y)
	if scale.y <= 0.0:
		scale.y = 1.0
	position.y = new_size.y * scale.y * -1
	size = new_size
	modulate = Color(1.0, 1.0, 1.0, 0.0)
	visible = true

	# --- ASSIGN TEXT ---
	title.text = title_text + str(custom_data)
	description.text = description_text

	# --- SHOW WITH ANIMATION ---
	current_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_parallel(true)
	current_tween.tween_property(self, "position:y", 0.0, 1.0)
	current_tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1.0)

	show_timer.start(duration + 1.0)
	await show_timer.timeout

	# --- HIDE WITH ANIMATION ---
	current_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_parallel(true)
	current_tween.tween_property(self, "position:y", new_size.y * scale.y * -1, 1.0)
	current_tween.tween_property(self, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1.0)

	hide_timer.start()
	await hide_timer.timeout
	hide()

	# Debug info
	print("Notification hidden. Final position:", position, " Visible:", visible)

func task_notify(task_instance_id: int = 0, correct: bool = true) -> void:
	var first_incomplete = TaskManager.get_first_incomplete_task()
	if first_incomplete and first_incomplete is Dictionary:
		if first_incomplete["name"] == "Check on Employee #":
			var worker_id = first_incomplete["worker_to_check"].worker_identity.worker_id
			notify(first_incomplete["name"], first_incomplete["description"], worker_id)
		elif first_incomplete["name"] == "Clean Up the Mess on Floor #":
			var current_floor = first_incomplete["current_floor"]
			notify(first_incomplete["name"], first_incomplete["description"], str(current_floor))
		else:
			notify(first_incomplete["name"], first_incomplete["description"])
