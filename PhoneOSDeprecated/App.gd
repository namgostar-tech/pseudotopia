class_name AppDeprecated
extends Panel

@export var home_indicator : HomeIndicator

@onready var phone_os: OperatingSystem = $"../.."

var alpha = 1.0

func _init():
	anchors_preset = PRESET_FULL_RECT

func _physics_process(delta):
	modulate = Color(1.0, 1.0, 1.0, alpha)
	if home_indicator and home_indicator.visible:
		global_position = home_indicator.global_position + ((home_indicator.size - size) * scale)
		var new_scale : Vector2 = Vector2.ONE * clamp(remap(home_indicator.global_position.y, 941.0, 600.0, 1.0, 0.3), 0.5, 1.1)
		scale = lerp(scale, new_scale, delta * 10)
	if phone_os.app_switching:
		var mouse_pos = get_global_mouse_position()
		var mouse_over : bool = (mouse_pos.x > global_position.x and mouse_pos.x < global_position.x + (size.x * scale.x))\
							and (mouse_pos.y > global_position.y and mouse_pos.y < global_position.y + (size.y * scale.y))
		if Input.is_action_just_pressed("ui_accept") and mouse_over:
			phone_os.open_app(self, global_position, scale, alpha)

func close_app():
	phone_os.close_app(self)

func app_switcher():
	phone_os.app_switcher(self)
