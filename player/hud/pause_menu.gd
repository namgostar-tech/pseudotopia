extends PanelContainer

@export var blur : Panel
@export var user_interface: Control
@export var in_game : bool = false

@onready var resume_button : Button = $MarginContainer/MainMenu/Resume
@onready var main_menu: VBoxContainer = $MarginContainer/MainMenu
@onready var settings_menu: Control = $MarginContainer/SettingsMenu
@onready var game_settings_menu: VBoxContainer = $MarginContainer/GameSettingsMenu
@onready var fov_label: Label = $MarginContainer/GameSettingsMenu/FOV/VBoxContainer/FovLabel
@onready var fov_slider: HSlider = $MarginContainer/GameSettingsMenu/FOV/VBoxContainer/FovSlider
@onready var sensitivity_label: Label = $MarginContainer/GameSettingsMenu/Sensitivity/VBoxContainer/SensitivityLabel
@onready var sensitivity_slider: HSlider = $MarginContainer/GameSettingsMenu/Sensitivity/VBoxContainer/SensitivitySlider

var fov : int
var sensitivity : float

var menus
var current_menu

func _set_current_menu(menu: Control) -> void:
	current_menu = menu
	for m in menus:
		if m == current_menu:
			m.show()
		else:
			m.hide()

func _ready() -> void:
	menus = [main_menu, settings_menu, game_settings_menu]
	_set_current_menu(main_menu)
	
	settings_menu.back_pressed.connect(_on_back_pressed)
	SettingsManager.settings_changed.connect(_on_settings_changed)
	
	# Initial scale application
	_update_gui_scale(SettingsManager.current_settings)
	
	if in_game:
		var current_game_settings = Global.load_game_settings()
		if current_game_settings is Dictionary:
			fov = current_game_settings.get("fov", 75)
			sensitivity = current_game_settings.get("sensitivity", 1.0)
		else:
			fov = 75
			sensitivity = 1.0
		await get_tree().create_timer(0.1).timeout
		apply_game_settings()
	
func pause() -> void:
	resume_button.grab_focus()
	get_tree().paused = true
	show()
	if Global.level and Global.level.player:
		Global.level.player.RETICLE.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	blur.show()
	var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_parallel(true)
	tween.tween_property(blur.material, "shader_parameter/brightness", 0.4, 0.6)
	tween.tween_property(blur.material, "shader_parameter/radius", 20.0, 0.6)

func resume() -> void:
	get_tree().paused = false
	hide()
	if Global.level and Global.level.player:
		Global.level.player.RETICLE.show()
	var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_parallel(true)
	tween.tween_property(blur.material, "shader_parameter/brightness", 1.0, 0.2)
	tween.tween_property(blur.material, "shader_parameter/radius", 0.0, 0.2)
	await get_tree().create_timer(0.2).timeout
	if !visible:
		blur.hide()
	#Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_resume_pressed() -> void:
	resume()

func _on_quit_to_menu_pressed() -> void:
	get_tree().change_scene_to_file(LevelRegistry.MAIN_MENU)

func _on_exit_pressed() -> void:
	get_tree().quit()

func _on_video_settings_pressed() -> void:
	_set_current_menu(settings_menu)

func _on_game_settings_pressed() -> void:
	_set_current_menu(game_settings_menu)
	fov_slider.value = fov
	fov_label.text = "Field of View: " + str(fov)
	sensitivity_slider.value = sensitivity
	sensitivity_label.text = "Sensitivity: " + str(sensitivity)

func _on_back_pressed() -> void:
	_set_current_menu(main_menu)

func _on_settings_changed(new_settings: Dictionary) -> void:
	_update_gui_scale(new_settings)

func _update_gui_scale(settings: Dictionary) -> void:
	if user_interface:
		var scale_value = settings.get("gui_scale", 1.0)
		user_interface.scale = Vector2.ONE * scale_value

func apply_game_settings() -> void:
	if Global.level and Global.level.player:
		Global.level.player.CAMERA.fov = fov
		Global.level.player.MOUSE_SENSITIVITY = sensitivity
	var game_settings_dict = {
		"fov" : fov,
		"sensitivity" : sensitivity
	}
	Global.save_game_settings(game_settings_dict)

func _on_fov_slider_value_changed(value: float) -> void:
	fov = int(value)
	fov_label.text = "Field of View: " + str(value)
	apply_game_settings()

func _on_sensitivity_slider_value_changed(value: float) -> void:
	sensitivity = value
	sensitivity_label.text = "Sensitivity: " + str(value)
	apply_game_settings()
