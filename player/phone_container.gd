extends SubViewportContainer

@export_range(0.1, 1.0) var phone_view_scale : float
@onready var look_at_home_button: Node2D = $LookAtHomeButton
@onready var look_at_lock_button: Node2D = $LookAtLockButton
@onready var look_at_app: Node2D = $LookAtApp

var window_size : Vector2i
var window_mode : int
var ui_scale : float = 1.0
var in_use : bool

func _process(delta) -> void:
	if (DisplayServer.window_get_size() != window_size and get_tree().root.content_scale_mode == Window.CONTENT_SCALE_MODE_DISABLED)\
	or (get_viewport().content_scale_size != window_size and get_tree().root.content_scale_mode == Window.CONTENT_SCALE_MODE_VIEWPORT):
		if get_tree().root.content_scale_mode == Window.CONTENT_SCALE_MODE_DISABLED:
			window_size = DisplayServer.window_get_size()
		else:
			window_size = get_viewport().content_scale_size
		update_container(window_size, in_use)
	if Global.level and Global.level.player and in_use != Global.level.player.looking_at_phone:
		in_use = Global.level.player.looking_at_phone
		update_container(window_size, in_use)

func update_container(win_size, using) -> void:
	if using:
		scale = (Vector2.ONE * (win_size.y / size.y) * phone_view_scale) / get_tree().root.content_scale_factor
		position = ((window_size / get_tree().root.content_scale_factor) / 2.0) - ((size * scale) / 2.0)
	else:
		position = Vector2.ZERO - (size * scale)
