extends Application

@onready var label: Label = $VBoxContainer/Label
@onready var clocked_in_at: Label = $VBoxContainer/ClockedInAt
@onready var button: Button = $VBoxContainer/Button
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

func _ready() -> void:
	TaskManager.task_created.connect(task_created)

func _process(delta: float) -> void:
	label.text = desktop_os.time_string

func _on_button_pressed() -> void:
	if button.text == "Clock In":
		var data_center := Global.level as DataCenter
		if data_center:
			data_center.clocked_in = true
			data_center.clocked_in_at = desktop_os.os_time
		clocked_in_at.text = "Clocked in at " + desktop_os.time_string
		clocked_in_at.show()
		button.disabled = true
		button.text = "Clock Out"
		TaskManager.complete_task("clock_in")
		audio_stream_player.play()
	else:
		clocked_in_at.text = "Clocked out at " + desktop_os.time_string
		button.disabled = true
		audio_stream_player.pitch_scale = 0.5
		audio_stream_player.play()
		button.text = "Clock In"
		var first_incomplete : Dictionary = TaskManager.get_first_incomplete_task()
		if first_incomplete:
			if first_incomplete["name"] == "Clock Out":
				TaskManager.complete_task("clock_out")
				TaskManager.create_task_instance("go_to_cafe_night")
				Global.night = true

func task_created(task_id) -> void:
	if TaskManager.active_task_instances[task_id]["name"] == "Clock Out":
		button.disabled = false
