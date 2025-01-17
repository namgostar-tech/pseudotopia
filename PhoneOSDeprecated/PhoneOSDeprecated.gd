class_name OperatingSystemDeprecated
extends Control

@onready var dynamic_island = $DynamicIsland
@onready var charging_circle = $ChargingCircle
@onready var apps = $Apps
@onready var home_screen: HomeScreen = $Apps/HomeScreen

var charging : bool = false
var os_time : Vector2
var battery : float = 0.0
var time_string : String
var brightness : float = 0.8
var app_switching : bool = false

func _process(delta):
	os_time = get_tree().current_scene.game_time
	charging_circle.value = battery
	if charging:
		battery += delta
		charging_circle.show()
	else:
		battery -= delta
		charging_circle.hide()
	if battery > 100:
		battery = 100
	elif battery < 0:
		battery = 0
	brightness = dynamic_island.brightness_bar.slider.value
	if os_time.x < 10:
		time_string = str(int(os_time.y)) + ":0" + str(int(os_time.x))
	else:
		time_string = str(int(os_time.y)) + ":" + str(int(os_time.x))
		
func open_app(new_app : App, from_pos : Vector2 = Vector2(250, 510), from_scale : Vector2 = Vector2.ZERO, from_alpha : float = 0.0):
	var app = new_app
	var curr_app = apps.get_child(-1)
	if curr_app.name != app.name or app_switching:
		if curr_app != home_screen and !app_switching:
			close_app(curr_app, true)
		var opened_app : App = null
		home_screen.blur()
		app_switching = false
		for child in apps.get_children():
			if child.name == app.name:
				opened_app = child
		if opened_app:
			opened_app.move_to_front()
			app = opened_app
		else:
			apps.add_child(app)
		app.global_position = from_pos
		app.scale = from_scale
		app.alpha = from_alpha
		var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_parallel(true)
		tween.tween_property(app, "global_position", Vector2.ZERO, 0.6)
		tween.tween_property(app, "scale", Vector2.ONE, 0.6)
		tween.tween_property(app, "alpha", 1.0, 0.6)
		if app.home_indicator:
			app.home_indicator.hide()
			await get_tree().create_timer(0.6).timeout
			app.home_indicator.scale = Vector2.ONE
			app.home_indicator.global_position = Vector2(0, 941)
			app.home_indicator.show()

func close_app(old_app : App, new_app : bool = false, to_pos : Vector2 = Vector2(250, 510), to_scale : Vector2 = Vector2.ZERO, to_alpha : float = 0.0):
	var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_parallel(true)
	home_screen.unblur()
	app_switching = false
	if old_app.home_indicator:
		old_app.home_indicator.hide()
	tween.tween_property(old_app, "global_position", to_pos, 0.6)
	tween.tween_property(old_app, "scale", to_scale, 0.6)
	tween.tween_property(old_app, "alpha", to_alpha, 0.6)
	await get_tree().create_timer(0.6).timeout
	if !new_app:
		home_screen.move_to_front()

func app_switcher(app : App, to_pos : Vector2 = Vector2(325, 205), to_scale : Vector2 = Vector2(0.2, 0.2), to_alpha : float = 1.0):
	app_switching = true
	open_switcher(app, to_pos, to_scale, to_alpha)
	var other_apps = apps.get_children().duplicate()
	other_apps.erase(home_screen)
	other_apps.erase(app)
	var index = 1
	for this_app in other_apps:
		open_switcher(this_app, Vector2(to_pos.x - ((app.size.x * to_scale.x) * index) - index * 30, to_pos.y), to_scale, to_alpha)
		index += 1

func open_switcher(app : App, to_pos : Vector2, to_scale : Vector2, to_alpha : float):
	var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_parallel(true)
	if app.home_indicator:
		app.home_indicator.hide()
	app.move_to_front()
	tween.tween_property(app, "global_position", to_pos, 0.6)
	tween.tween_property(app, "scale", to_scale, 0.6)
	tween.tween_property(app, "alpha", to_alpha, 0.6)
