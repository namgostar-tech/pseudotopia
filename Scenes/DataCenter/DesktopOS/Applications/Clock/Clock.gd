extends Application

@onready var label: Label = $VBoxContainer/Label
@onready var clocked_in_at: Label = $VBoxContainer/ClockedInAt
@onready var button: Button = $VBoxContainer/Button

func _ready() -> void:
	TaskManager.task_created.connect(task_created)

func _process(delta: float) -> void:
	label.text = desktop_os.time_string

func _on_button_pressed() -> void:
	if button.text == "Clock In":
		get_tree().current_scene.clocked_in = true
		get_tree().current_scene.clocked_in_at = desktop_os.os_time
		clocked_in_at.text = "Clocked in at " + desktop_os.time_string
		clocked_in_at.show()
		button.disabled = true
		button.text = "Clock Out"
		TaskManager.complete_task("clock_in")
	else:
		clocked_in_at.text = "Clocked out at " + desktop_os.time_string
		button.disabled = true
		button.text = "Clock In"

func task_created(task_id):
	if TaskManager.active_task_instances[task_id]["name"] == "Clock Out":
		button.disabled = false
