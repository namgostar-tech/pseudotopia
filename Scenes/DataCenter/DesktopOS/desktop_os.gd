class_name DesktopOS
extends Control

@onready var home_screen: Control = $HomeScreen
@onready var lock_screen: Control = $LockScreen
@onready var application_button_container: GridContainer = $HomeScreen/ApplicationButtonContainer
@onready var applications: Control = $Applications

@export var application_container : PackedScene

var os_time : Vector2
var time_string : String
var am_pm : String = "AM"

func _ready():
	for child in application_button_container.get_children():
		if child is ApplicationButton:
			child.application_pressed.connect(open_application)

func open_application(application_button):
	var new_application_container : ApplicationContainer = application_container.instantiate()
	new_application_container.application = application_button.application
	applications.add_child(new_application_container)

func _process(delta: float) -> void:
	update_time_string()

func update_time_string():
	os_time = get_tree().current_scene.game_time
	if os_time.x < 10:
		time_string = str(int(os_time.y) % 12) + ":0" + str(int(os_time.x))
	else:
		time_string = str(int(os_time.y) % 12) + ":" + str(int(os_time.x))
	
	if os_time.y > 11:
		am_pm = "PM"
	else:
		am_pm = "AM"
