extends Catwalk

@onready var wooden_door: Door = $"641A/WoodenDoor"
@onready var end_door: Door = $"641A/Hallway/WoodenDoor"
@onready var end_room_theme: RaytracedAudioPlayer3D = $"641A/Hallway/EndRoomTheme"

func _ready() -> void:
	super._ready()
	wooden_door.interacted.connect(on_beginning_door_interacted)
	end_door.interacted.connect(on_end_door_interacted)

func on_beginning_door_interacted():
	get_tree().current_scene.ground_floor_theme.volume_linear = 0.0
	get_tree().current_scene.server_room_theme.volume_linear = 0.0
	get_tree().current_scene.basement_theme.volume_linear = 0.0
	get_tree().current_scene.player.add_anxiety(-10.0)
	get_tree().current_scene.passive_anxiety = 0.0

func on_end_door_interacted():
	end_room_theme.play()
