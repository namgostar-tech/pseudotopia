extends Control

var phone_os: OperatingSystem
@onready var time: Label = $Time
@onready var day: Label = $Time/Day
@onready var title: Label = $Panel/VBoxContainer/Title
@onready var body: Label = $Panel/VBoxContainer/Body
@onready var panel: PanelContainer = $Panel

var days = ["Monday", "Tuesday", "Wednesday", "Thursday", "FriYAY!"]

func _ready() -> void:
	day.text = days[Global.day]

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	time.text = phone_os.time_string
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

func unlock() -> void:
	var tween = create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position:y", -340, 0.5)
	tween.tween_callback(phone_os.unlock)

func lock() -> void:
	var tween = create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position:y", 0, 0.5)
	tween.tween_callback(phone_os.lock)
