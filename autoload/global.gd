## Global Autoload Singleton for Pseudotopia.
##
## Manages high-level game state including day/night cycles, calendar progression,
## global persistence (user://), video and game settings, and safe scene transitions.
extends Node

## File paths for persistent user data
var video_settings_path: String = "user://video_settings.tres"
var game_settings_path: String = "user://game_settings.tres"
var global_save_path: String = "user://global_save.tres"

## Ephemeral carry-over data between scene loads
var carry_over_data: Dictionary = {}

## Debug overlay reference (assigned by DebugOverlay in Player/debug.gd)
var debug: Node = null

## Calendar days enum
enum DAYS { MONDAY, TUESDAY, WEDNESDAY, THURSDAY, FRIDAY, SATURDAY, SUNDAY }

## Current in-game day
var day: DAYS = DAYS.MONDAY

## True if night phase of current day is active
var night: bool = false

## In-memory snapshot of global save data
var global_save_dict: Dictionary = {}

func _enter_tree() -> void:
	UserDataPaths.prepare()
	video_settings_path = UserDataPaths.resolve(video_settings_path)
	game_settings_path = UserDataPaths.resolve(game_settings_path)
	global_save_path = UserDataPaths.resolve(global_save_path)


func _ready() -> void:
	var loaded = load_global()
	if loaded is Dictionary and not loaded.is_empty():
		global_save_dict = loaded
		day = global_save_dict.get("day", DAYS.MONDAY)
		night = global_save_dict.get("night", false)
	else:
		save_global()

## Saves video configuration dictionary to disk.
func save_video_settings(video_settings_dict: Dictionary) -> void:
	var file := FileAccess.open(UserDataPaths.resolve(video_settings_path), FileAccess.WRITE)
	if file:
		file.store_var(video_settings_dict)

## Loads video configuration dictionary from disk, or returns null if not found.
func load_video_settings() -> Variant:
	var path := UserDataPaths.resolve(video_settings_path)
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		if file:
			return file.get_var()
	return null

## Clears all game save files and resets state to default Monday morning.
func clear_save_files() -> void:
	carry_over_data = {}
	global_save_dict = {}
	day = DAYS.MONDAY
	night = false
	var save_paths := [
		UserDataPaths.resolve("user://apartment_save.tres"),
		UserDataPaths.resolve("user://data_center_save.tres"),
		UserDataPaths.resolve("user://cafe_save.tres"),
	]
	for save_path in save_paths:
		var file := FileAccess.open(save_path, FileAccess.WRITE)
		if file:
			file.store_var({})
	save_global()
	var reloaded = load_global()
	if reloaded is Dictionary:
		global_save_dict = reloaded

## Saves general gameplay settings dictionary to disk.
func save_game_settings(game_settings_dict: Dictionary) -> void:
	var file := FileAccess.open(UserDataPaths.resolve(game_settings_path), FileAccess.WRITE)
	if file:
		file.store_var(game_settings_dict)

## Loads general gameplay settings from disk, or returns null if not found.
func load_game_settings() -> Variant:
	var path := UserDataPaths.resolve(game_settings_path)
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		if file:
			return file.get_var()
	return null

## Persists global state (current scene, day, night) to global_save_path.
func save_global() -> void:
	var file := FileAccess.open(UserDataPaths.resolve(global_save_path), FileAccess.WRITE)
	if not file:
		return
	var current_scene_path := "res://levels/apartment/apartment.tscn"
	if is_inside_tree():
		var tree := get_tree()
		if tree and tree.current_scene:
			var current_scene = tree.current_scene
			if current_scene.has_method("save_data"):
				current_scene_path = current_scene.scene_file_path
	var global_dict_to_save := {
		"current_scene": current_scene_path,
		"day": day,
		"night": night
	}
	file.store_var(global_dict_to_save)
	global_save_dict = global_dict_to_save

## Old level scene paths stored in pre-reorganize global saves.
## Keys omit the res:// prefix; translate_saved_res_path strips that prefix before lookup.
const OLD_LEVEL_SCENE_PATHS := {
	"Scenes/Apartment/Apartment.tscn": "res://levels/apartment/apartment.tscn",
	"Scenes/Cafe/Cafe.tscn": "res://levels/cafe/cafe.tscn",
	"Scenes/DataCenter/DataCenter.tscn": "res://levels/data_center/data_center.tscn",
}

## Maps a saved res:// path from the old layout to the current layout.
func translate_saved_res_path(path: String) -> String:
	var key := path.trim_prefix("res://")
	if OLD_LEVEL_SCENE_PATHS.has(key):
		return OLD_LEVEL_SCENE_PATHS[key]
	return path

## Recursively rewrite old res:// paths inside a loaded save value.
func translate_save_value(value: Variant) -> Variant:
	if value is String:
		return translate_saved_res_path(value)
	if value is Dictionary:
		var translated := {}
		for key in value.keys():
			translated[key] = translate_save_value(value[key])
		return translated
	if value is Array:
		var translated_array: Array = []
		for item in value:
			translated_array.append(translate_save_value(item))
		return translated_array
	return value

## Loads global state dictionary from disk, or returns null if not found.
## Old level paths are translated so continue-game never falls back to a reset.
func load_global() -> Variant:
	var path := UserDataPaths.resolve(global_save_path)
	if FileAccess.file_exists(path):
		var file := FileAccess.open(path, FileAccess.READ)
		if file:
			var loaded = file.get_var()
			if loaded is Dictionary:
				return translate_save_value(loaded)
			return loaded
	return null

## Handles cinematic player transition to a new scene with inventory stowage and state persistence.
func change_to_scene(to_scene: String, show_date_time: bool = false) -> void:
	var current = get_tree().current_scene
	if current and "player" in current and current.player:
		current.player.close_eyes()
	await get_tree().create_timer(1.0).timeout
	close_out_inventory()
	await get_tree().create_timer(0.2).timeout
	if get_tree().current_scene and get_tree().current_scene.has_method("save_data"):
		get_tree().current_scene.save_data()
	if show_date_time:
		get_tree().change_scene_to_file("res://menus/date_time.tscn")
	else:
		get_tree().change_scene_to_file(to_scene)

## Stows held items into inventory prior to level unload to prevent orphan nodes.
func close_out_inventory() -> void:
	var current = get_tree().current_scene
	if not (current and "player" in current and current.player):
		return
	var player = current.player
	if not (player and "HAND" in player and player.HAND and "INVENTORY_INTERFACE" in player and player.INVENTORY_INTERFACE):
		return
	match player.HAND.get_child_count():
		1:
			player.INVENTORY_INTERFACE.pick_up(player.HAND.get_child(0))
		2:
			player.INVENTORY_INTERFACE.pick_up(player.HAND.get_child(0))
			player.HAND.get_child(1).queue_free()

