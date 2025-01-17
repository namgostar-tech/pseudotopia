class_name GameScene
extends Node3D

@export var save_path : String = "user://save.tres"
@export var player: Player 
@export var world_environment: WorldEnvironment
@export var reflection_probes : ProbeCollection

var lights : Array[Lamp]
var game_time := Vector2(30, 6)
var ready_to_save : bool
var timer : Timer

func _ready():
	TaskManager.clear_tasks()
	load_data()
	timer = Timer.new()
	add_child(timer)
	timer.wait_time = 60
	timer.start()
	timer.timeout.connect(increment_time)

func increment_time():
	game_time.x += 1

func _process(delta):
	if game_time.x >= 60:
		game_time.x -= 60
		game_time.y += 1
	if game_time.y >= 24:
		game_time.y -= 24
	Global.save_global()

func save_data(dict_arg : Dictionary = {}):
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	var save_dictionary = {
		"game_time" : game_time,
		#"player_global_transform" : player.global_transform,
		"player_inventory" : player.INVENTORY_INTERFACE.PRIMARY_INVENTORY.save_inv_array()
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
		"player_inventory" : get_tree().current_scene.player.INVENTORY_INTERFACE.PRIMARY_INVENTORY.save_inv_array()
	}
	file.store_var(save_dictionary)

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

func load_data():
	for drop in get_tree().get_nodes_in_group("Drops"):
		drop.queue_free()
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		var load_dictionary : Dictionary = file.get_var()
		var player_state_args : Dictionary = {}
		if load_dictionary.has("game_time"):
			game_time = load_dictionary["game_time"]
		if load_dictionary.has("player_inventory"):
			player.INVENTORY_INTERFACE.PRIMARY_INVENTORY.load_inv_array(load_dictionary["player_inventory"])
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
		#	print(load_dictionary["instanced_drops"].size())

	if Global.carry_over_data.has("game_time"):
		game_time = Global.carry_over_data["game_time"]

	if Global.carry_over_data.has("player_inventory"):
		player.INVENTORY_INTERFACE.PRIMARY_INVENTORY.load_inv_array(Global.carry_over_data["player_inventory"])

	ready_to_save = true
