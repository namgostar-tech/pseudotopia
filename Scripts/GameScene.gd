## Core Level Base Class for Pseudotopia.
##
## All playable environment scenes (Apartment, DataCenter, Cafe, Lundeen) inherit
## from GameScene. Defines the lifecycle contract for player references, dynamic
## game time progression linked to TaskManager, audio bus attenuation curves,
## and user:// state persistence.
class_name GameScene
extends Node3D

## File path to save level runtime state upon transition.
@export var save_path: String = "user://save.tres"

## File path for loading daytime level state.
@export var load_path_day: String = "user://load.tres"

## File path for loading nighttime level state.
@export var load_path_night: String = "user://load.tres"

## Direct reference to the player instance in this level.
@export var player: Player 

## World environment node for post-processing and lighting.
@export var world_environment: WorldEnvironment

## Collection of reflection probes in the scene.
@export var reflection_probes: ProbeCollection

## Animation curve mapping task progress ratio to game time progression speed.
@export var time_scale: Curve

## Audio curve attenuating ambient music bus volume as player anxiety rises.
@export var music_to_silence_curve: Curve

## Audio curve modulating anxiety music bus volume as player anxiety rises.
@export var anxiety_to_silence_curve: Curve

## Audio stream player for the scene's anxiety musical motif.
@export var anxiety_theme: AudioStreamPlayer


var lights : Array[Lamp]
var game_time := Vector2(30, 6)
var game_time_task_started := Vector2(30, 6)
var game_time_pending := Vector2(30, 6)
var ready_to_save : bool
var timer : Timer
var current_task
var begin_incrementing_time : bool = false
var play_time_between_tasks : float = 0.0
var game_time_between_tasks : float = 0.0
var instances_between_tasks : int = 0
var in_between_tasks : bool = false
var passive_anxiety = 0.00001
var floors_disabled : Array = [0]
var employees_terminated : Dictionary = {}
var _ambient_bus_idx : int = -1
var _anxiety_bus_idx : int = -1

func _enter_tree() -> void:
	save_path = UserDataPaths.resolve(save_path)
	load_path_day = UserDataPaths.resolve(load_path_day)
	load_path_night = UserDataPaths.resolve(load_path_night)


func _ready() -> void:
	TaskManager.clear_tasks()
	TaskManager.task_completed.connect(on_task_completed)
	TaskManager.task_created.connect(on_task_created)
	_ambient_bus_idx = AudioServer.get_bus_index("Ambient")
	_anxiety_bus_idx = AudioServer.get_bus_index("Anxiety")
	AudioServer.set_bus_volume_linear(_anxiety_bus_idx, 0.0)
	anxiety_theme.play()
	if Global.night:
		load_data(load_path_night)
	else:
		load_data(load_path_day)
	timer = Timer.new()
	add_child(timer)
	timer.wait_time = 1
	timer.start()
	timer.one_shot = false
	timer.timeout.connect(increment_time)
	Global.save_global()

func increment_time() -> void:
	set_pending_game_time()
	var minutes_to_complete_task = time_vector_to_minutes(game_time_pending) - time_vector_to_minutes(game_time_task_started)
	var minutes_remaining = time_vector_to_minutes(game_time_pending) - time_vector_to_minutes(game_time)
	var minutes_passed = time_vector_to_minutes(game_time) - time_vector_to_minutes(game_time_task_started)
	var progress : float = minutes_passed / minutes_to_complete_task
	var seconds_per_minute = 999.0
	if current_task and current_task["game_time_effect"] == 0:
		if current_task["name"] == "Wait for Further Instruction":
			seconds_per_minute = compute_between_task_play_time_effect() / minutes_to_complete_task
			timer.wait_time = seconds_per_minute
			in_between_tasks = true
	elif current_task:
		seconds_per_minute = current_task["game_time_effect"] / minutes_to_complete_task
		timer.wait_time = seconds_per_minute / time_scale.sample(progress)
		in_between_tasks = false
	if begin_incrementing_time and minutes_remaining > 1.0:
		game_time.x += 1
	else:
		begin_incrementing_time = true
	timer.start()

func _process(_delta: float) -> void:
	if game_time.x >= 60:
		game_time.x -= 60
		game_time.y += 1
	if game_time.y >= 24:
		game_time.y -= 24
	AudioServer.set_bus_volume_linear(_ambient_bus_idx, music_to_silence_curve.sample(player.anxiety))
	AudioServer.set_bus_volume_linear(_anxiety_bus_idx, anxiety_to_silence_curve.sample(player.anxiety))

func set_pending_game_time() -> void:
	var first_incomplete_task = TaskManager.get_first_incomplete_task()
	if first_incomplete_task and current_task != first_incomplete_task:
		current_task = first_incomplete_task
		game_time_task_started = game_time
		if current_task["game_time_effect"] == 0 and current_task["name"] == "Wait for Further Instruction":
			game_time_pending = game_time + Vector2(compute_between_task_game_time_effect(), 0)
		else:
			game_time_pending = game_time + Vector2(current_task["game_time_effect"], 0)
		if game_time_pending.x >= 60:
			game_time_pending.x -= 60
			game_time_pending.y += 1
		if game_time_pending.y >= 24:
			game_time_pending.y -= 24

func compute_between_task_game_time_effect() -> float:
	if game_time_between_tasks != 0 and instances_between_tasks != 0:
		return game_time_between_tasks / instances_between_tasks
	else:
		return 0.0

func compute_between_task_play_time_effect() -> float:
	if play_time_between_tasks != 0 and instances_between_tasks != 0:
		return play_time_between_tasks / instances_between_tasks
	else:
		return 0.0

func on_task_completed(task_instance_id: int, correct: bool) -> void:
	if current_task and task_instance_id == current_task["instance_id"]:
		game_time = game_time_pending
		set_pending_game_time()

func on_task_created(task_instance_id: int) -> void:
	if task_instance_id and current_task and task_instance_id != current_task["instance_id"]:
		set_pending_game_time()

func time_vector_to_minutes(time : Vector2) -> float:
	return (time.y * 60.0) + time.x

func save_data(dict_arg : Dictionary = {}) -> void:
	var file = FileAccess.open(UserDataPaths.resolve(save_path), FileAccess.WRITE)
	var save_dictionary = {
		"game_time" : game_time,
		#"player_global_transform" : player.global_transform,
		"player_inventory" : player.INVENTORY_INTERFACE.PRIMARY_INVENTORY.save_inv_array(),
		"player_balance" : player.balance,
		"player_stock_balances" : player.stock_balances,
		"employees_terminated" : employees_terminated
		#"player_camera_rotation" : player._camera_rotation,
		#"player_camera_height" : player.camera_height,
		#"player_rotation" : player._player_rotation,
		#"player_camera_controller_global_transform" : player.CAMERA_CONTROLLER.global_transform,
		#"player_state_args" : player.STATE_MACHINE.CURRENT_STATE.state_args,
		#"player_state" : player.STATE_MACHINE.CURRENT_STATE.name,
		#"instanced_drops" : get_instanced_drops_as_dicts_array()
	}
	for key in dict_arg.keys():
		save_dictionary[key] = dict_arg[key]
	Global.carry_over_data = {
		"game_time" : get_tree().current_scene.game_time,
		"player_inventory" : player.INVENTORY_INTERFACE.PRIMARY_INVENTORY.save_inv_array(),
		"player_balance" : player.balance,
		"player_stock_balances" : player.stock_balances,
		"employees_terminated" : employees_terminated
	}
	file.store_var(save_dictionary)
	Global.save_global()

func get_instanced_drops_as_dicts_array(hand_only : bool = false) -> Array:
	var drop_dicts_array : Array = []
	for drop in get_tree().get_nodes_in_group("Drops"):
		var in_hand = drop.get_parent() == player.HAND
		if hand_only == in_hand:
			var drop_dict: Dictionary = {
				"path": drop.scene_file_path,
				"item": drop.item.resource_path,
				"quantity": drop.quantity,
				"global_transform": drop.global_transform,
				"linear_velocity": drop.linear_velocity,
				"angular_velocity": drop.angular_velocity,
				"in_hand": in_hand
			}
			drop_dicts_array.append(drop_dict)
	return drop_dicts_array

func load_data(load_from_path: String) -> void:
	for drop in get_tree().get_nodes_in_group("Drops"):
		drop.queue_free()
	load_from_path = UserDataPaths.resolve(load_from_path)
	if FileAccess.file_exists(load_from_path):
		var file = FileAccess.open(load_from_path, FileAccess.READ)
		var load_dictionary : Dictionary = file.get_var()
		var player_state_args : Dictionary = {}
		if load_dictionary.has("game_time"):
			pass
			#game_time = load_dictionary["game_time"]
		if load_dictionary.has("player_inventory"):
			player.INVENTORY_INTERFACE.PRIMARY_INVENTORY.load_inv_array(load_dictionary["player_inventory"])
		if load_dictionary.has("player_balance"):
			player.balance = load_dictionary["player_balance"]
		if load_dictionary.has("player_stock_balances"):
			player.stock_balances = load_dictionary["player_stock_balances"]
		if load_dictionary.has("employees_terminated"):
			employees_terminated = load_dictionary["employees_terminated"]
		#if load_dictionary.has("player_global_transform"):
		#	player.global_transform = load_dictionary["player_global_transform"]
		#if load_dictionary.has("player_camera_rotation"):
		#	player._camera_rotation = load_dictionary["player_camera_rotation"]
		#if load_dictionary.has("player_camera_height"):
		#	player.camera_height = load_dictionary["player_camera_height"]
		#if load_dictionary.has("player_rotation"):
		#	player._player_rotation = load_dictionary["player_rotation"]
		#if load_dictionary.has("player_camera_controller_global_transform"):
		#	player.CAMERA_CONTROLLER.global_transform = load_dictionary["player_camera_controller_global_transform"]
		#if load_dictionary.has("player_state_args"):
		#	for arg in load_dictionary["player_state_args"].keys():
		#		if load_dictionary["player_state_args"][arg] is NodePath:
		#			player_state_args[arg] = get_node(load_dictionary["player_state_args"][arg])
		#		else:
		#			player_state_args[arg] = load_dictionary["player_state_args"][arg]
		#if load_dictionary.has("player_state"):
		#	player.STATE_MACHINE.on_child_transition(load_dictionary["player_state"], player_state_args)
		#if load_dictionary.has("instanced_drops"):
		#	var already_in_hand : bool = Global.carry_over_data.has("player_hand") and Global.carry_over_data["player_hand"].size() > 0
		#	if already_in_hand:
		#		var new_drop_dict : Dictionary = Global.carry_over_data["player_hand"][0]
		#		var new_drop_scene : PackedScene = load(new_drop_dict["path"])
		#		var new_drop : Drop = new_drop_scene.instantiate()
		#		new_drop.item = load(new_drop_dict["item"])
		#		new_drop.quantity = new_drop_dict["quantity"]
		#		var new_material = new_drop.mesh.material_override.duplicate()
		#		new_material.set_shader_parameter("in_hand", true)
		#		new_drop.mesh.material_override = new_material
		#		new_drop.mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		#		if new_drop is Phone:
		#			var new_screen_material = new_drop.screen_mesh.material_override.duplicate()
		#			new_screen_material.set_flag(0, true)
		#			new_drop.screen_mesh.material_override = new_screen_material
		#		new_drop.freeze = true
		#		new_drop.COLLISION_SHAPE_3D.disabled = true
		#		player.HAND.add_child(new_drop)
		#	for drop_dict in load_dictionary["instanced_drops"]:
		#		var new_drop_scene : PackedScene = load(drop_dict["path"])
		#		var new_drop : Drop = new_drop_scene.instantiate()
		#		new_drop.item = load(drop_dict["item"])
		#		new_drop.quantity = drop_dict["quantity"]
		#		var new_material = new_drop.mesh.material_override.duplicate()
		#		new_material.set_shader_parameter("in_hand", false)
		#		new_drop.mesh.material_override = new_material
		#		new_drop.mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		#		if new_drop is Phone:
		#			var new_screen_material = new_drop.screen_mesh.material_override.duplicate()
		#			new_screen_material.set_flag(0, false)
		#			new_drop.screen_mesh.material_override = new_screen_material
		#		new_drop.global_transform = drop_dict["global_transform"]
		#		new_drop.linear_velocity = drop_dict["linear_velocity"]
		#		new_drop.angular_velocity = drop_dict["angular_velocity"]
		#		get_tree().root.add_child(new_drop)

	#if Global.carry_over_data.has("game_time"):
		#game_time = Global.carry_over_data["game_time"]
#
	#if Global.carry_over_data.has("player_inventory"):
		#player.INVENTORY_INTERFACE.PRIMARY_INVENTORY.load_inv_array(Global.carry_over_data["player_inventory"])
#
	#if Global.carry_over_data.has("player_balance"):
		#player.balance = Global.carry_over_data["player_balance"]

	ready_to_save = true
