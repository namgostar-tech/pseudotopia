extends Control

@onready var desktop_os: DesktopOS = $".."
@onready var home: Button = $TaskBar/TaskBarContainer/Home
@onready var main_menu: Panel = $MainMenu
@onready var time_label: Label = $TaskBar/Time
@onready var date_label: Label = $TaskBar/Date

func _ready():
	main_menu.hide()

func _on_home_pressed() -> void:
	main_menu.visible = !main_menu.visible

func _process(delta):
	time_label.text = desktop_os.time_string
