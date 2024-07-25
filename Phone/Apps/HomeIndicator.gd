class_name HomeIndicator
extends Control

@onready var bar: Panel = $Bar
@onready var app: App = $".."

var mouse_over : bool = false
var grabbed : bool = false
var mouse_down : Vector2
var grabbed_at : Vector2
var hold_position : Vector2
var hold_checking : bool = false

func _physics_process(delta):
	center_bar()
	scale = app.scale
	
	if grabbed:
		global_position.x = lerp(global_position.x, get_global_mouse_position().x - (mouse_down.x * scale.x), delta * 8)
		global_position.y = lerp(global_position.y, get_global_mouse_position().y - (mouse_down.y * scale.y), delta * 10)
		if get_global_mouse_position().distance_to(grabbed_at) > 50.0:
			if hold_checking:
				hold_position = lerp(hold_position, get_global_mouse_position(), delta * 13)
			else:
				hold_checking = true
				hold_position = grabbed_at
	
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and mouse_over and visible:
		if !grabbed:
			grab()
		
	if !Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or !visible:
		if grabbed:
			release()

func _on_mouse_entered() -> void:
	mouse_over = true
	var tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_parallel(true)
	tween.tween_property(bar, "position:y", 45, 0.3)
	tween.tween_property(bar, "size:x", 210, 0.3)
	tween.tween_property(bar, "size:y", 8, 0.3)

func _on_mouse_exited() -> void:
	mouse_over = false
	var tween = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_parallel(true)
	tween.tween_property(bar, "position:y", 52, 0.3)
	tween.tween_property(bar, "size:x", 180, 0.3)
	tween.tween_property(bar, "size:y", 6, 0.3)

func center_bar():
	bar.position.x = (size.x / 2.0) - (bar.size.x / 2.0)

func grab():
	grabbed = true
	grabbed_at = get_global_mouse_position()
	mouse_down = get_global_mouse_position() - global_position

func release():
	grabbed = false
	if hold_checking and get_global_mouse_position().y > hold_position.y:
		hold_checking = false
		var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).set_parallel(true)
		tween.tween_property(self, "position", Vector2(0, 941), 0.5)
		tween.tween_property(self, "scale", Vector2.ONE, 0.5)
	elif hold_checking and get_global_mouse_position().distance_to(hold_position) < 5.0:
		hold_checking = false
		app.app_switcher()
	else:
		hold_checking = false
		app.close_app()
