extends Control

@onready var desktop_os: DesktopOS = $".."
@onready var home: Button = $TaskBar/TaskBarContainer/Home
@onready var main_menu: Panel = $MainMenu
@onready var time_label: Label = $TaskBar/Time
@onready var date_label: Label = $TaskBar/Date

var dates = ["Monday 1/14", "Tuesday 1/15", "Wednesday 1/16", "Thursday 1/17", "FriYAY! 1/18"]

func _ready():
	main_menu.hide()

func _on_home_pressed() -> void:
	main_menu.visible = !main_menu.visible

func _process(delta):
	time_label.text = desktop_os.time_string
	date_label.text = dates[Global.day]

func _on_sign_out_pressed() -> void:
	desktop_os.lock_screen.show()
	var first_incomplete = TaskManager.get_first_incomplete_task()
	if first_incomplete:
		if first_incomplete["name"] == "Clock Out":
			TaskManager.complete_task("clock_out")
			TaskManager.create_task_instance("go_to_cafe_night")
			Global.night = true

func _on_minimize_all_pressed() -> void:
	for application_container in desktop_os.applications.get_children():
		application_container.minimize()
