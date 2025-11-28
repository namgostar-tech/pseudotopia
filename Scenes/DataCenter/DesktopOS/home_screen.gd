extends Control

@onready var desktop_os: DesktopOS = $".."
@onready var home: Button = $TaskBar/TaskBarContainer/Home
@onready var main_menu: Panel = $MainMenu
@onready var time_label: Label = $TaskBar/Time
@onready var date_label: Label = $TaskBar/Date
@onready var panel: PanelContainer = $Panel
@onready var title: Label = $Panel/VBoxContainer/Title
@onready var body: Label = $Panel/VBoxContainer/Body

var dates = ["Monday 1/14", "Tuesday 1/15", "Wednesday 1/16", "Thursday 1/17", "FriYAY! 1/18"]

func _ready():
	main_menu.hide()

func _on_home_pressed() -> void:
	main_menu.visible = !main_menu.visible

func _process(delta):
	time_label.text = desktop_os.time_string
	date_label.text = dates[Global.day]
	var first_incomplete_task = TaskManager.get_first_incomplete_task()
	if first_incomplete_task and first_incomplete_task is Dictionary:
		panel.show()
		if first_incomplete_task["name"] == "Check on Employee #":
			var worker_id = first_incomplete_task["worker_to_check"].worker_identity.worker_id
			title.text = first_incomplete_task["name"] + str(worker_id)
			body.text = first_incomplete_task["description"]
		elif first_incomplete_task["name"] == "Clean Up the Mess on Floor #":
			var current_floor = first_incomplete_task["current_floor"]
			title.text = first_incomplete_task["name"] + str(current_floor)
			body.text = first_incomplete_task["description"]
		else:
			title.text = first_incomplete_task["name"]
			body.text = first_incomplete_task["description"]
	else:
		panel.hide()

#func _on_sign_out_pressed() -> void:
	#desktop_os.lock_screen.show()
	#var first_incomplete = TaskManager.get_first_incomplete_task()
	#if first_incomplete:
		#if first_incomplete["name"] == "Clock Out":
			#TaskManager.complete_task("clock_out")
			#TaskManager.create_task_instance("go_to_cafe_night")
			#Global.night = true

func _on_minimize_all_pressed() -> void:
	for application_container in desktop_os.applications.get_children():
		application_container.minimize()
