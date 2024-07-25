extends Node

@export var player : Player = null

var save_path = "user://save.tres"
var video_settings_path = "user://video_settings.tres"
var game_settings_path = "user://game_settings.tres"

var debug
var game_time := Vector2(30, 6)
var ready_to_save : bool

func _process(delta):
	game_time.x += delta
	#debug.add_property("Time", game_time, 5)
	if game_time.x >= 60:
		game_time.x -= 60
		game_time.y += 1
	if game_time.y >= 24:
		game_time.y -= 24
	if ready_to_save:
		save_data()

func save_data():
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	var save_dictionary = {
		"game_time" : game_time,
		"player_global_transform" : player.global_transform,
		"player_inventory" : player.INVENTORY_INTERFACE.PRIMARY_INVENTORY.save_inv_array(),
		"player_camera_rotation" : player._camera_rotation,
		"player_rotation" : player._player_rotation
	}
	file.store_var(save_dictionary)

func load_data():
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		var load_dictionary : Dictionary = file.get_var()
		if load_dictionary.has("game_time"):
			game_time = load_dictionary["game_time"]
		if load_dictionary.has("player_global_transform"):
			player.global_transform = load_dictionary["player_global_transform"]
		if load_dictionary.has("player_inventory"):
			player.INVENTORY_INTERFACE.PRIMARY_INVENTORY.load_inv_array(load_dictionary["player_inventory"])
		if load_dictionary.has("player_camera_rotation"):
			player._camera_rotation = load_dictionary["player_camera_rotation"]
		if load_dictionary.has("player_rotation"):
			player._player_rotation = load_dictionary["player_rotation"]
	ready_to_save = true

func save_video_settings(video_settings_dict):
	var file = FileAccess.open(video_settings_path, FileAccess.WRITE)
	file.store_var(video_settings_dict)

func load_video_settings():
	if FileAccess.file_exists(video_settings_path):
		var file = FileAccess.open(video_settings_path, FileAccess.READ)
		return file.get_var()
	return null

func save_game_settings(game_settings_dict):
	var file = FileAccess.open(game_settings_path, FileAccess.WRITE)
	file.store_var(game_settings_dict)

func load_game_settings():
	if FileAccess.file_exists(game_settings_path):
		var file = FileAccess.open(game_settings_path, FileAccess.READ)
		return file.get_var()
	return null
