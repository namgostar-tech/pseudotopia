extends Control

#@onready var pause_menu: PanelContainer = $PauseMenu
@onready var main: VBoxContainer = $Main
@onready var eyes_closed: ColorRect = $EyesClosed

var debug_number : int = 0

func _on_settings_pressed() -> void:
	#pause_menu.show()
	main.hide()

func _ready() -> void:
	get_tree().paused = false

func _on_enter_home_pressed() -> void:
	eyes_closed.show()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	var tween = get_tree().create_tween().set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)
	tween.tween_property(eyes_closed, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1)
	await get_tree().create_timer(1.1).timeout
	get_tree().change_scene_to_file("res://Menus/DateTime.tscn")

func _on_enter_model_viewer_pressed() -> void:
	get_tree().change_scene_to_file("res://JustForFun/ModelViewer.tscn")

func _on_new_game_pressed() -> void:
	Global.clear_save_files()
	_on_enter_home_pressed()
	
