## Display & Video Settings Manager Autoload for Pseudotopia.
##
## Manages window resolutions, vsync, max FPS, GUI scaling, and safe temporary
## resolution applying with countdown revert timers.
extends Node

## Emitted when active video settings are modified.
signal settings_changed(new_settings: Dictionary)

## Emitted when a temporary video setting starts its confirmation countdown.
signal revert_timer_started(time_left: float)

## Emitted every frame while countdown timer is ticking.
signal revert_timer_updated(time_left: float)

## Emitted when user confirms settings and cancels revert countdown.
signal revert_canceled

var video_settings_path: String = "user://video_settings.tres"

var current_settings: Dictionary = {}
var last_confirmed_settings: Dictionary = {}
var revert_timer: Timer
var revert_duration: int = 9

func _enter_tree() -> void:
	UserDataPaths.prepare()
	video_settings_path = UserDataPaths.resolve(video_settings_path)

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	# Setup countdown revert timer
	revert_timer = Timer.new()
	revert_timer.one_shot = true
	revert_timer.timeout.connect(_on_revert_timer_timeout)
	add_child(revert_timer)
	
	# Load or default
	load_settings()
	apply_settings(current_settings)
	last_confirmed_settings = current_settings.duplicate()


func _process(_delta: float) -> void:
	if not revert_timer.is_stopped():
		revert_timer_updated.emit(ceil(revert_timer.time_left))

func get_default_settings() -> Dictionary:
	return {
		"vsync_mode": DisplayServer.VSYNC_ENABLED,
		"max_fps": 0,
		"window_mode": DisplayServer.WINDOW_MODE_WINDOWED,
		"scale_mode": Window.CONTENT_SCALE_MODE_DISABLED,
		"window_width": 1152,
		"window_height": 648,
		"gui_scale": 1.0
	}

func load_settings() -> void:
	var path := UserDataPaths.resolve(video_settings_path)
	if FileAccess.file_exists(path):
		var file = FileAccess.open(path, FileAccess.READ)
		var loaded_data = file.get_var()
		if loaded_data is Dictionary:
			current_settings = get_default_settings()
			current_settings.merge(loaded_data, true)
			return
	
	current_settings = get_default_settings()

func save_settings() -> void:
	var file = FileAccess.open(UserDataPaths.resolve(video_settings_path), FileAccess.WRITE)
	file.store_var(current_settings)

func apply_settings(settings: Dictionary) -> void:
	# VSync
	DisplayServer.window_set_vsync_mode(settings.get("vsync_mode", DisplayServer.VSYNC_ENABLED))
	
	# Max FPS
	Engine.max_fps = settings.get("max_fps", 0)
	
	# Window Mode
	var win_mode = settings.get("window_mode", DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_mode(win_mode)
	
	# Scale Mode
	var s_mode = settings.get("scale_mode", Window.CONTENT_SCALE_MODE_DISABLED)
	get_tree().root.content_scale_mode = s_mode
	
	# Resolution
	var w = settings.get("window_width", 1152)
	var h = settings.get("window_height", 648)
	get_viewport().content_scale_size = Vector2i(w, h)
	if win_mode == DisplayServer.WINDOW_MODE_WINDOWED:
		DisplayServer.window_set_size(Vector2i(w, h))
	
	# GUI Scale - Needs to be handled by the UI components themselves listening to the signal
	# or we can try to find the UI root. For now, we'll emit the signal.
	
	current_settings = settings.duplicate()
	settings_changed.emit(current_settings)

func apply_temporary(new_settings: Dictionary) -> void:
	apply_settings(new_settings)
	revert_timer.start(revert_duration)
	revert_timer_started.emit(revert_duration)

func confirm_settings() -> void:
	revert_timer.stop()
	last_confirmed_settings = current_settings.duplicate()
	save_settings()
	revert_canceled.emit()

func revert_settings() -> void:
	revert_timer.stop()
	apply_settings(last_confirmed_settings)
	revert_canceled.emit()

func _on_revert_timer_timeout() -> void:
	revert_settings()
