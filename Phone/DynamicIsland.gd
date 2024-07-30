extends Panel

@onready var phone_os = $".."
@onready var di_container = $DynamicIslandContainer
@onready var time_label = $DynamicIslandContainer/Time
@onready var expand_button = $DynamicIslandContainer/ExpandButton
@onready var arrow_tex = $DynamicIslandContainer/ExpandButton/ArrowTex
@onready var lock_button = $DynamicIslandContainer/LockButton
@onready var battery_display = $DynamicIslandContainer/BatteryDisplay
@onready var service_display = $DynamicIslandContainer/ServiceDisplay
@onready var brightness_bar = $DynamicIslandContainer/BrightnessBar
@onready var volume_bar = $DynamicIslandContainer/VolumeBar

@export var lock_app : Resource

var open : bool = false
var expanded : bool = false

func _physics_process(delta):
	time_label.text = phone_os.time_string
	if !get_tree().current_scene.player.looking_at_phone:
		open = false
		expanded = false
	if expanded:
		adjust_dynamic_island(24, 452, 258, 10, delta)
		adjust_time_label(false, 10, delta)
		arrow_tex.rotation_degrees = lerpf(arrow_tex.rotation_degrees, 180, delta * 10)
		expand_button.alpha = lerpf(lock_button.alpha, 1.0, delta * 20)
		lock_button.alpha = lerpf(lock_button.alpha, 0.0, delta * 20)
		brightness_bar.alpha = lerpf(brightness_bar.alpha, 1.0, delta * 10)
		brightness_bar.slider.mouse_filter = MOUSE_FILTER_STOP
		volume_bar.alpha = lerpf(volume_bar.alpha, 1.0, delta * 10)
		volume_bar.slider.mouse_filter = MOUSE_FILTER_STOP
	elif open:
		adjust_dynamic_island(24, 452, 96, 10, delta)
		adjust_time_label(true, 10, delta)
		adjust_expand_button(96)
		adjust_lock_button(96)
		arrow_tex.rotation_degrees = lerpf(arrow_tex.rotation_degrees, 0, delta * 10)
		expand_button.alpha = lerpf(lock_button.alpha, 1.0, delta * 20)
		lock_button.alpha = lerpf(lock_button.alpha, 1.0, delta * 20)
		brightness_bar.alpha = lerpf(brightness_bar.alpha, -4.0, delta * 20)
		brightness_bar.slider.mouse_filter = MOUSE_FILTER_IGNORE
		volume_bar.alpha = lerpf(volume_bar.alpha, -2.0, delta * 20)
		volume_bar.slider.mouse_filter = MOUSE_FILTER_IGNORE
	else:
		adjust_dynamic_island(21, 124, 50, 10, delta)
		adjust_time_label(true, 10, delta)
		adjust_expand_button()
		adjust_lock_button()
		arrow_tex.rotation_degrees = lerpf(arrow_tex.rotation_degrees, 0, delta * 10)
		expand_button.alpha = lerpf(lock_button.alpha, 0.0, delta * 20)
		lock_button.alpha = lerpf(lock_button.alpha, 0.0, delta * 20)
		brightness_bar.alpha = lerpf(brightness_bar.alpha, -4.0, delta * 20)
		brightness_bar.slider.mouse_filter = MOUSE_FILTER_IGNORE
		volume_bar.alpha = lerpf(volume_bar.alpha, -2.0, delta * 20)
		volume_bar.slider.mouse_filter = MOUSE_FILTER_IGNORE

func adjust_dynamic_island(pos_y, size_x, size_y, d_time, delta):
	di_container.position.y = lerpf(di_container.position.y, pos_y, delta * d_time)
	di_container.size.x = lerpf(di_container.size.x, size_x, delta * d_time)
	di_container.size.y = lerpf(di_container.size.y, size_y, delta * d_time)
	di_container.position.x = 250 - (di_container.size.x / 2.0)

func adjust_time_label(centered, d_time, delta):
	if centered:
		var center = (di_container.size.x - (time_label.size.x * time_label.scale.x)) / 2
		if open or expanded:
			time_label.position.x = lerpf(time_label.position.x, center, delta * d_time)
		else:
			time_label.position.x = center
		battery_display.position.x = lerpf(battery_display.position.x, -200, delta * d_time)
		battery_display.alpha = lerpf(battery_display.alpha, -5.0, delta * d_time)
		service_display.position.x = lerpf(service_display.position.x, -100, delta * d_time / 2)
		service_display.alpha = lerpf(service_display.alpha, -1.5, delta * d_time / 2)
	else:
		var right = di_container.size.x - (time_label.size.x * time_label.scale.x) - 34
		if time_label.text.length() > 4:
			service_display.position.x = lerpf(service_display.position.x, 240, delta * d_time)
		else:
			service_display.position.x = lerpf(service_display.position.x, 252, delta * d_time)
		time_label.position.x = lerpf(time_label.position.x, right, delta * d_time)
		battery_display.position.x = lerpf(battery_display.position.x, 137, delta * d_time)
		battery_display.alpha = lerpf(battery_display.alpha, 1.0, delta * d_time)
		service_display.alpha = lerpf(service_display.alpha, 1.0, delta * d_time)
		
	if open or expanded:
		time_label.position.y = lerpf(time_label.position.y, 19, delta * d_time)
		time_label.scale = lerp(time_label.scale, Vector2.ONE, delta * d_time)
	else:
		time_label.position.y = lerpf(time_label.position.y, 7, delta * d_time)
		time_label.scale = lerp(time_label.scale, Vector2(0.6,0.6), delta * d_time)

func adjust_expand_button(max_container_size = 1000):
	if di_container.size.y < max_container_size:
		expand_button.size.y = di_container.size.y - 28
	
func adjust_lock_button(max_container_size = 1000):
	if di_container.size.y < max_container_size:
		lock_button.size.y = di_container.size.y - 28
	
func _on_mouse_entered():
	open = true

func _on_mouse_exited():
	open = false

func _on_expand_button_pressed():
	expanded = !expanded

func _on_lock_button_pressed():
	phone_os.open_app(lock_app.instantiate())
