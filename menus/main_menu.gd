extends Control

#@onready var pause_menu: PanelContainer = $PauseMenu
@onready var main: VBoxContainer = $Main
@onready var settings_panel: Control = $SettingsPanel
@onready var settings_menu: Control = $SettingsPanel/SettingsMenu
@onready var eyes_closed: ColorRect = $EyesClosed
@onready var music: AudioStreamPlayer = $Music

var debug_number : int = 0

func _ready() -> void:
	get_tree().paused = false
	settings_menu.back_pressed.connect(_on_settings_back_pressed)

func _on_settings_pressed() -> void:
	main.hide()
	settings_panel.show()

func _on_settings_back_pressed() -> void:
	settings_panel.hide()
	main.show()

func _on_enter_home_pressed() -> void:
	eyes_closed.show()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	var tween = get_tree().create_tween().set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)
	tween.tween_property(eyes_closed, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1)
	await get_tree().create_timer(1.1).timeout
	get_tree().change_scene_to_file("res://menus/date_time.tscn")

func _on_enter_model_viewer_pressed() -> void:
	get_tree().change_scene_to_file("res://tools/model_viewer/model_viewer.tscn")

func _on_new_game_pressed() -> void:
	Global.clear_save_files()
	_on_enter_home_pressed()
