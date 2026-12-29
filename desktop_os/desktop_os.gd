class_name DesktopOS
extends Control

@onready var home_screen: Control = $HomeScreen
#@onready var lock_screen: Control = $LockScreen
@onready var application_button_container: GridContainer = $HomeScreen/ApplicationButtonContainer
@onready var applications: Control = $Applications
@onready var task_bar_container: HBoxContainer = $HomeScreen/TaskBar/TaskBarContainer
@onready var warning: Label = $Warning
@onready var workstation: OperableInterface = $"../../.."
@onready var audio_stream_player: AudioStreamPlayer = get_node_or_null("AudioStreamPlayer")
@onready var click_sound: AudioStreamPlayer = $ClickSound
@onready var tips_look_at: Node2D = $"../../TipsLookAt"

@export var application_container : PackedScene
@export var clock_application : PackedScene

var os_time : Vector2
var time_string : String
var am_pm : String = "AM"
var mouse_over : Control

var server_room_floor_selected : int = 2

func _ready():
	for child in application_button_container.get_children():
		if child is ApplicationButton:
			child.application_pressed.connect(open_application)
	for child in task_bar_container.get_children():
		if child is ApplicationButton:
			child.application_pressed.connect(open_application)
	open_application_from_packed_scene(clock_application)
	if Global.level and Global.level.player and Global.level.player.tutorial:
		Global.level.player.tutorial.tips_look_at = tips_look_at

func warn(warning_text):
	warning.show()
	warning.global_position = get_global_mouse_position()
	warning.text = warning_text

func unwarn():
	warning.hide()

func open_application_from_packed_scene(packed_scene):
	var new_application_container : ApplicationContainer = application_container.instantiate()
	new_application_container.application = packed_scene
	applications.add_child(new_application_container)
	new_application_container.move_to_front()

func open_application(application_button):
	var current_application_container : ApplicationContainer
	for child in applications.get_children():
		if child is ApplicationContainer and child.application == application_button.application:
			current_application_container = child
	if current_application_container:
		current_application_container.show()
		current_application_container.move_to_front()
	else:
		var new_application_container : ApplicationContainer = application_container.instantiate()
		new_application_container.application = application_button.application
		applications.add_child(new_application_container)
		new_application_container.move_to_front()

func _process(delta: float) -> void:
	update_time_string()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		click_sound.play()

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
