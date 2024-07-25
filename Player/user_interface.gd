extends Control

@onready var pause_menu: PanelContainer = $PauseMenu

var window_size

func _process(delta) -> void:
	if (DisplayServer.window_get_size() != window_size and get_tree().root.content_scale_mode == Window.CONTENT_SCALE_MODE_DISABLED)\
	or (get_viewport().content_scale_size != window_size and get_tree().root.content_scale_mode == Window.CONTENT_SCALE_MODE_VIEWPORT):
		if get_tree().root.content_scale_mode == Window.CONTENT_SCALE_MODE_DISABLED:
			window_size = DisplayServer.window_get_size()
		else:
			window_size = get_viewport().content_scale_size
	size = Vector2(window_size) / scale
	position = (Vector2(window_size) / 2.0) - ((size * scale) / 2.0)
	pause_menu.pivot_offset = pause_menu.size / 2
	pause_menu.scale = scale
