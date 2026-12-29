class_name OperatingSystem
extends Control

@onready var home_button: TextureButton = $HomeButton
@onready var os_container: Control = $OSContainer
@onready var home_screen: HomeScreen = $OSContainer/HomeScreen
@onready var lock_screen: Control = $OSContainer/LockScreen
@onready var app_container: Control = $OSContainer/AppContainer
@onready var time_label: Label = $TopBar/TimeLabel
@onready var top_bar: Panel = $TopBar

signal home_button_pressed

var locked : bool = true
var brightness : float = 0.8
var charging : bool = false
var app_in_use : App = null
var os_time : Vector2
var time_string : String
var am_pm : String = "AM"

func _ready() -> void:
	home_screen.phone_os = self
	lock_screen.phone_os = self

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		_on_lock_button_pressed()

func _process(delta: float) -> void:
	update_time_string()
	if locked or (app_in_use and app_in_use.name == "Sloppr"):
		top_bar.hide()
	else:
		top_bar.show()

func update_time_string():
	if Global.level:
		os_time = Global.level.game_time
	var display_hour = int(os_time.y) % 12
	if display_hour == 0:
		display_hour = 12
	if os_time.x < 10:
		time_string = str(display_hour) + ":0" + str(int(os_time.x))
	else:
		time_string = str(display_hour) + ":" + str(int(os_time.x))
	
	if os_time.y > 11:
		am_pm = "PM"
	else:
		am_pm = "AM"
		
	time_label.text = time_string + " " + am_pm

func _on_home_button_pressed() -> void:
	home_button_pressed.emit()
	if locked:
		lock_screen.unlock()
	if app_in_use:
		app_in_use.close()
		app_in_use = null

func open_app(app : PackedScene, app_name : StringName):
	var existing_app_instance = null
	for child in app_container.get_children():
		if child is App:
			if app_name == child.name:
				existing_app_instance = child
			else:
				child.hide()
	if !existing_app_instance:
		var new_app_instance = app.instantiate()
		app_container.add_child(new_app_instance)
		app_in_use = new_app_instance
		new_app_instance.open()
	else:
		app_in_use = existing_app_instance
		existing_app_instance.open()

func unlock():
	locked = false

func lock():
	locked = true

func _on_lock_button_pressed() -> void:
	if !locked:
		lock_screen.lock()
