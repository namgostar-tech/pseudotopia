extends Application

@onready var label: Label = $VBoxContainer/Label
@onready var clocked_in_at: Label = $VBoxContainer/ClockedInAt
@onready var button: Button = $VBoxContainer/Button

func _process(delta: float) -> void:
	label.text = desktop_os.time_string

func _on_button_pressed() -> void:
	get_tree().current_scene.clocked_in = true
	get_tree().current_scene.clocked_in_at = desktop_os.os_time
	clocked_in_at.text = "Clocked in at " + desktop_os.time_string
	clocked_in_at.show()
	button.text = "Clock Out"
	button.disabled = true
	TaskManager.complete_task("clock_in")
