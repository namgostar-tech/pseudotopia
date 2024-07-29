extends Node3D

@onready var player: Player = $Player
@onready var world_environment: WorldEnvironment = $Environment/WorldEnvironment

var lights : Array[Lamp]

func _ready():
	get_tree().call_group("Lamps", "turn_off")
	get_tree().call_group("Lamps", "turn_on")
	player.open_eyes()
	
