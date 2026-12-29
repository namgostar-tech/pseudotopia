extends Control

signal back_pressed

@onready var vsync_check: CheckButton = $VBoxContainer/VSync
@onready var max_fps_spin: SpinBox = $VBoxContainer/MaxFPS
@onready var window_mode_opt: OptionButton = $VBoxContainer/Window
@onready var stretch_check: CheckButton = $VBoxContainer/Stretch
@onready var width_spin: SpinBox = $VBoxContainer/Width
@onready var height_spin: SpinBox = $VBoxContainer/Height
@onready var gui_scale_spin: SpinBox = $VBoxContainer/GuiScale

@onready var confirm_overlay: PanelContainer = $VBoxContainer/ConfirmationOverlay
@onready var revert_label: Label = $VBoxContainer/ConfirmationOverlay/VBoxContainer/RevertLabel
@onready var keep_button: Button = $VBoxContainer/ConfirmationOverlay/VBoxContainer/HBoxContainer/KeepChanges
@onready var revert_button: Button = $VBoxContainer/ConfirmationOverlay/VBoxContainer/HBoxContainer/Revert
@onready var back_button: Button = $VBoxContainer/Back

var is_dirty: bool = false

func _ready() -> void:
	# Connect to SettingsManager signals
	SettingsManager.settings_changed.connect(_on_settings_changed)
	SettingsManager.revert_timer_updated.connect(_on_revert_timer_updated)
	SettingsManager.revert_canceled.connect(_on_revert_canceled)
	
	# Initial UI update
	_update_ui_from_settings(SettingsManager.current_settings)
	
	# Connect UI signals
	vsync_check.toggled.connect(_on_setting_changed)
	max_fps_spin.value_changed.connect(_on_setting_changed)
	window_mode_opt.item_selected.connect(_on_setting_changed)
	stretch_check.toggled.connect(_on_setting_changed)
	width_spin.value_changed.connect(_on_setting_changed)
	height_spin.value_changed.connect(_on_setting_changed)
	gui_scale_spin.value_changed.connect(_on_setting_changed)
	
	keep_button.pressed.connect(_on_keep_changes_pressed)
	revert_button.pressed.connect(_on_revert_pressed)
	
	# Reserve space but hide
	confirm_overlay.modulate.a = 0.0
	confirm_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	confirm_overlay.show()

func _update_ui_from_settings(settings: Dictionary) -> void:
	# Block signals to prevent feedback loop
	var signals_blocked = [vsync_check, max_fps_spin, window_mode_opt, stretch_check, width_spin, height_spin, gui_scale_spin]
	for node in signals_blocked:
		node.set_block_signals(true)
		
	vsync_check.button_pressed = settings.get("vsync_mode", DisplayServer.VSYNC_ENABLED) == DisplayServer.VSYNC_ENABLED
	max_fps_spin.value = settings.get("max_fps", 0)
	
	var win_mode = settings.get("window_mode", DisplayServer.WINDOW_MODE_WINDOWED)
	if win_mode == DisplayServer.WINDOW_MODE_WINDOWED:
		window_mode_opt.select(0)
	elif win_mode == DisplayServer.WINDOW_MODE_MAXIMIZED:
		window_mode_opt.select(1)
	else:
		window_mode_opt.select(2)
		
	stretch_check.button_pressed = settings.get("scale_mode", Window.CONTENT_SCALE_MODE_DISABLED) == Window.CONTENT_SCALE_MODE_VIEWPORT
	width_spin.value = settings.get("window_width", 1152)
	height_spin.value = settings.get("window_height", 648)
	gui_scale_spin.value = settings.get("gui_scale", 1.0)
	
	for node in signals_blocked:
		node.set_block_signals(false)

func _on_setting_changed(_arg = null) -> void:
	var new_settings = SettingsManager.current_settings.duplicate()
	
	new_settings["vsync_mode"] = DisplayServer.VSYNC_ENABLED if vsync_check.button_pressed else DisplayServer.VSYNC_DISABLED
	new_settings["max_fps"] = int(max_fps_spin.value)
	
	match window_mode_opt.selected:
		0: new_settings["window_mode"] = DisplayServer.WINDOW_MODE_WINDOWED
		1: new_settings["window_mode"] = DisplayServer.WINDOW_MODE_MAXIMIZED
		2: new_settings["window_mode"] = DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	
	new_settings["scale_mode"] = Window.CONTENT_SCALE_MODE_VIEWPORT if stretch_check.button_pressed else Window.CONTENT_SCALE_MODE_DISABLED
	new_settings["window_width"] = int(width_spin.value)
	new_settings["window_height"] = int(height_spin.value)
	new_settings["gui_scale"] = gui_scale_spin.value
	
	SettingsManager.apply_temporary(new_settings)
	SettingsManager.apply_temporary(new_settings)
	confirm_overlay.modulate.a = 1.0
	confirm_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	keep_button.grab_focus()
	back_button.text = "Back (Revert Changes)"

func _on_settings_changed(new_settings: Dictionary) -> void:
	_update_ui_from_settings(new_settings)

func _on_revert_timer_updated(time_left: int) -> void:
	revert_label.text = "Reverting in " + str(time_left) + " seconds..."

func _on_revert_canceled() -> void:
	confirm_overlay.modulate.a = 0.0
	confirm_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back_button.text = "Back"
	_update_ui_from_settings(SettingsManager.current_settings)

func _on_keep_changes_pressed() -> void:
	SettingsManager.confirm_settings()

func _on_revert_pressed() -> void:
	SettingsManager.revert_settings()

func _on_back_pressed() -> void:
	if confirm_overlay.modulate.a > 0.0:
		SettingsManager.revert_settings()
	back_pressed.emit()
