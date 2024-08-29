extends Node

var video_settings_path = "user://video_settings.tres"
var game_settings_path = "user://game_settings.tres"
var carry_over_data : Dictionary = {}

var debug

func _process(delta: float) -> void:
	if get_tree().current_scene is GameScene and get_tree().current_scene.ready_to_save:
		carry_over_data = {
			"game_time" : get_tree().current_scene.game_time,
			"player_inventory" : get_tree().current_scene.player.INVENTORY_INTERFACE.PRIMARY_INVENTORY.save_inv_array(),
			"player_hand" : get_tree().current_scene.get_instanced_drops_as_dicts_array(true)
		}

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
