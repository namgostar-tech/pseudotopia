extends Node

var video_settings_path = "user://video_settings.tres"
var game_settings_path = "user://game_settings.tres"
var global_save_path = "user://global_save.tres"
var carry_over_data : Dictionary = {}

var debug
enum DAYS {MONDAY, TUESDAY, WEDNESDAY, THURSDAY, FRIDAY, SATURDAY, SUNDAY}

var day = DAYS.MONDAY
var night : bool = false

var global_save_dict = {}

func _ready() -> void:
	global_save_dict = load_global()
	if global_save_dict:
		day = global_save_dict["day"]
		night = global_save_dict["night"]
	else:
		save_global()

func save_video_settings(video_settings_dict):
	var file = FileAccess.open(video_settings_path, FileAccess.WRITE)
	file.store_var(video_settings_dict)

func load_video_settings():
	if FileAccess.file_exists(video_settings_path):
		var file = FileAccess.open(video_settings_path, FileAccess.READ)
		return file.get_var()
	return null

func clear_save_files():
	carry_over_data = {}
	global_save_dict = {}
	day = DAYS.MONDAY
	night = false
	var save_paths = ["user://apartment_save.tres", "user://data_center_save.tres", "user://cafe_save.tres"]
	for save_path in save_paths:
		var file = FileAccess.open(save_path, FileAccess.WRITE)
		file.store_var({})
	save_global()
	global_save_dict = load_global()

func save_game_settings(game_settings_dict):
	var file = FileAccess.open(game_settings_path, FileAccess.WRITE)
	file.store_var(game_settings_dict)

func load_game_settings():
	if FileAccess.file_exists(game_settings_path):
		var file = FileAccess.open(game_settings_path, FileAccess.READ)
		return file.get_var()
	return null

func save_global():
	var file = FileAccess.open(global_save_path, FileAccess.WRITE)
	var current_scene = get_tree().current_scene
	var current_scene_path = "res://Scenes/Apartment/Apartment.tscn"
	if current_scene is GameScene:
		current_scene_path = current_scene.scene_file_path
	var global_dict_to_save = {
		"current_scene" : current_scene_path,
		"day" : day,
		"night" : night
	}
	file.store_var(global_dict_to_save)
	global_save_dict = global_dict_to_save

func load_global():
	if FileAccess.file_exists(global_save_path):
		var file = FileAccess.open(global_save_path, FileAccess.READ)
		return file.get_var()
	return null

func change_to_scene(to_scene : String, show_date_time : bool = false):
	var player = get_tree().current_scene.player
	if player:
		player.close_eyes()
	await get_tree().create_timer(1).timeout
	close_out_inventory()
	await get_tree().create_timer(0.2).timeout
	if get_tree().current_scene is GameScene:
		get_tree().current_scene.save_data()
	if show_date_time:
		get_tree().change_scene_to_file("res://Menus/DateTime.tscn")
	else:
		get_tree().change_scene_to_file(to_scene)

func close_out_inventory():
	var player = get_tree().current_scene.player
	match player.HAND.get_child_count():
		1:
			player.INVENTORY_INTERFACE.pick_up(player.HAND.get_child(0))
		2:
			player.INVENTORY_INTERFACE.pick_up(player.HAND.get_child(0))
			player.HAND.get_child(1).queue_free()
	
