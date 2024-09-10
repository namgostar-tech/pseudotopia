extends PanelContainer

@export var blur : Panel
@export var user_interface: Control
@export var in_game : bool = false

@onready var resume_button : Button = $MarginContainer/MainMenu/Resume
@onready var main_menu: VBoxContainer = $MarginContainer/MainMenu
@onready var video_settings_menu: VBoxContainer = $MarginContainer/VideoSettingsMenu
@onready var game_settings_menu: VBoxContainer = $MarginContainer/GameSettingsMenu
@onready var v_sync: CheckButton = $MarginContainer/VideoSettingsMenu/VSync
@onready var max_fps_box: SpinBox = $MarginContainer/VideoSettingsMenu/MaxFPS
@onready var window: OptionButton = $MarginContainer/VideoSettingsMenu/Window
@onready var stretch: CheckButton = $MarginContainer/VideoSettingsMenu/Stretch
@onready var width: SpinBox = $MarginContainer/VideoSettingsMenu/Width
@onready var height: SpinBox = $MarginContainer/VideoSettingsMenu/Height
@onready var guiscale: SpinBox = $MarginContainer/VideoSettingsMenu/GuiScale
@onready var fov_label: Label = $MarginContainer/GameSettingsMenu/FOV/VBoxContainer/FovLabel
@onready var fov_slider: HSlider = $MarginContainer/GameSettingsMenu/FOV/VBoxContainer/FovSlider
@onready var sensitivity_label: Label = $MarginContainer/GameSettingsMenu/Sensitivity/VBoxContainer/SensitivityLabel
@onready var sensitivity_slider: HSlider = $MarginContainer/GameSettingsMenu/Sensitivity/VBoxContainer/SensitivitySlider

var vsync_mode : int
var max_fps : int
var window_mode : int
var scale_mode : int
var window_width : int
var window_height : int
var gui_scale : float
var fov : int
var sensitivity : float

var menus
var current_menu

func _ready() -> void:
	menus = [main_menu, video_settings_menu, game_settings_menu]
	current_menu = main_menu
	var current_video_settings = Global.load_video_settings()
	if current_video_settings:
		vsync_mode = current_video_settings["vsync_mode"]
		max_fps = current_video_settings["max_fps"]
		window_mode = current_video_settings["window_mode"]
		scale_mode = current_video_settings["scale_mode"]
		window_width = current_video_settings["window_width"]
		window_height = current_video_settings["window_height"]
		gui_scale = current_video_settings["gui_scale"]
	else:
		vsync_mode = DisplayServer.VSYNC_ENABLED
		max_fps = 0
		window_mode = DisplayServer.WINDOW_MODE_WINDOWED
		scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
		window_width = 1152
		window_height = 648
		gui_scale = 1.0
	_on_apply_changes_pressed()
	if in_game:
		var current_game_settings : Dictionary = Global.load_game_settings()
		if current_game_settings:
			fov = current_game_settings["fov"]
			sensitivity = current_game_settings["sensitivity"]
		else:
			fov = 75
			sensitivity = 1.0
		await get_tree().create_timer(0.1).timeout
		apply_game_settings()
	
func _process(delta: float) -> void:
	for menu in menus:
		if menu == current_menu:
			menu.show()
		else:
			menu.hide()
	
func pause():
	resume_button.grab_focus()
	get_tree().paused = true
	show()
	get_tree().current_scene.player.RETICLE.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	blur.show()
	var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_parallel(true)
	tween.tween_property(blur.material, "shader_parameter/brightness", 0.4, 0.6)
	tween.tween_property(blur.material, "shader_parameter/radius", 20.0, 0.6)

func resume():
	get_tree().paused = false
	hide()
	get_tree().current_scene.player.RETICLE.show()
	var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_parallel(true)
	tween.tween_property(blur.material, "shader_parameter/brightness", 1.0, 0.2)
	tween.tween_property(blur.material, "shader_parameter/radius", 0.0, 0.2)
	await get_tree().create_timer(0.2).timeout
	if !visible:
		blur.hide()
	#Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_resume_pressed():
	resume()

func _on_quit_to_menu_pressed():
	get_tree().change_scene_to_file("res://Menus/MainMenu.tscn")

func _on_exit_pressed():
	get_tree().quit()

func _on_video_settings_pressed():
	current_menu = video_settings_menu
	v_sync.button_pressed = vsync_mode == DisplayServer.VSYNC_ENABLED
	
	if window_mode == DisplayServer.WINDOW_MODE_WINDOWED:
		window.select(0)
	elif window_mode == DisplayServer.WINDOW_MODE_MAXIMIZED:
		window.select(1)
	else:
		window.select(2)
	stretch.button_pressed = get_tree().root.content_scale_mode == Window.CONTENT_SCALE_MODE_VIEWPORT
	width.value = window_width
	height.value = window_height
	guiscale.value = gui_scale

func _on_game_settings_pressed() -> void:
	current_menu = game_settings_menu
	fov_slider.value = fov
	fov_label.text = "Field of View: " + str(fov)
	sensitivity_slider.value = sensitivity
	sensitivity_label.text = "Sensitivity: " + str(sensitivity)

func _on_back_pressed() -> void:
	current_menu = main_menu

func _on_v_sync_toggled(toggled_on: bool) -> void:
	if toggled_on:
		vsync_mode = DisplayServer.VSYNC_ENABLED
	else:
		vsync_mode = DisplayServer.VSYNC_DISABLED

func _on_max_fps_value_changed(value: float) -> void:
	max_fps = value

func _on_window_item_selected(index: int) -> void:
	if index == 0:
		window_mode = DisplayServer.WINDOW_MODE_WINDOWED
	if index == 1:
		window_mode = DisplayServer.WINDOW_MODE_MAXIMIZED
	if index == 2:
		window_mode = DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN

func _on_stretch_toggled(toggled_on: bool) -> void:
	if toggled_on:
		scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	else:
		scale_mode = Window.CONTENT_SCALE_MODE_DISABLED

func _on_width_changed(value : float) -> void:
	window_width = int(width.value)

func _on_height_changed(value : float) -> void:
	window_height = int(height.value)

func _on_gui_scale_value_changed(value: float) -> void:
	gui_scale = guiscale.value

func _on_apply_changes_pressed() -> void:
	DisplayServer.window_set_vsync_mode(vsync_mode)
	Engine.max_fps = max_fps
	DisplayServer.window_set_mode(window_mode)
	get_tree().root.content_scale_mode = scale_mode
	get_viewport().content_scale_size = Vector2i(window_width, window_height)
	if user_interface:
		user_interface.scale = Vector2.ONE * gui_scale
	var video_settings_dict = {
		"vsync_mode" : vsync_mode,
		"max_fps" : max_fps,
		"window_mode" : window_mode,
		"scale_mode" : scale_mode,
		"window_width" : window_width,
		"window_height" : window_height,
		"gui_scale" : gui_scale}
	Global.save_video_settings(video_settings_dict)

func apply_game_settings() -> void:
	get_tree().current_scene.player.CAMERA.fov = fov
	get_tree().current_scene.player.MOUSE_SENSITIVITY = sensitivity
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
