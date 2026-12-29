extends Control

#@onready var pause_menu: PanelContainer = $PauseMenu
@onready var main: VBoxContainer = $Main
@onready var eyes_closed: ColorRect = $EyesClosed

func _ready() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _on_try_again_pressed() -> void:
	eyes_closed.show()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	var tween = get_tree().create_tween().set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)
	tween.tween_property(eyes_closed, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1)
	await get_tree().create_timer(1.1).timeout
	get_tree().change_scene_to_file("res://menus/date_time.tscn")

func _on_main_menu_pressed() -> void:
	eyes_closed.show()
	var tween = get_tree().create_tween().set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)
	tween.tween_property(eyes_closed, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1)
	await get_tree().create_timer(1.1).timeout
	get_tree().change_scene_to_file("res://menus/main_menu.tscn")
	
