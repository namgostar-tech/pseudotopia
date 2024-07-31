extends Node3D

@export var save_path : String = "user://save.tres"
@export var player: Player 
@export var world_environment: WorldEnvironment
@export var reflection_probes : ProbeCollection

var lights : Array[Lamp]
var game_time := Vector2(30, 6)
var ready_to_save : bool

func _ready():
	get_tree().call_group("Lamps", "turn_off")
	get_tree().call_group("Lamps", "turn_on")
	player.open_eyes()
	
func _process(delta):
	game_time.x += delta
	if game_time.x >= 60:
		game_time.x -= 60
		game_time.y += 1
	if game_time.y >= 24:
		game_time.y -= 24
	if ready_to_save:
		save_data({"game_time" : Vector2(45, 6)})

func save_data(dict_arg : Dictionary = {}):
	var file = FileAccess.open(save_path, FileAccess.WRITE)
	var save_dictionary = {
		"game_time" : game_time,
		"player_global_transform" : player.global_transform,
		"player_inventory" : player.INVENTORY_INTERFACE.PRIMARY_INVENTORY.save_inv_array(),
		"player_camera_rotation" : player._camera_rotation,
		"player_camera_height" : player.camera_height,
		"player_rotation" : player._player_rotation,
		"player_state_args" : player.STATE_MACHINE.CURRENT_STATE.state_args,
		"player_state" : player.STATE_MACHINE.CURRENT_STATE.name
	}
	for key in dict_arg.keys():
		save_dictionary[key] = dict_arg[key]
	file.store_var(save_dictionary)

func load_data():
	if FileAccess.file_exists(save_path):
		var file = FileAccess.open(save_path, FileAccess.READ)
		var load_dictionary : Dictionary = file.get_var()
		var player_state_args : Dictionary = {}
		if load_dictionary.has("game_time"):
			game_time = load_dictionary["game_time"]
		if load_dictionary.has("player_global_transform"):
			player.global_transform = load_dictionary["player_global_transform"]
		if load_dictionary.has("player_inventory"):
			player.INVENTORY_INTERFACE.PRIMARY_INVENTORY.load_inv_array(load_dictionary["player_inventory"])
		if load_dictionary.has("player_camera_rotation"):
			player._camera_rotation = load_dictionary["player_camera_rotation"]
		if load_dictionary.has("player_camera_height"):
			player.camera_height = load_dictionary["player_camera_height"]
		if load_dictionary.has("player_rotation"):
			player._player_rotation = load_dictionary["player_rotation"]
		if load_dictionary.has("player_state_args"):
			for arg in load_dictionary["player_state_args"].keys():
				if load_dictionary["player_state_args"][arg] is NodePath:
					player_state_args[arg] = get_node(load_dictionary["player_state_args"][arg])
				else:
					player_state_args[arg] = load_dictionary["player_state_args"][arg]
		if load_dictionary.has("player_state"):
			player.STATE_MACHINE.on_child_transition(load_dictionary["player_state"], player_state_args)
	ready_to_save = true
