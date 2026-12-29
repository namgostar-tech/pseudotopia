extends Node3D

@onready var abdul_operable: Operable = $AbdulOperable
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var door_close: AudioStreamPlayer3D = $AbdulOperable/DoorClose
@onready var door_open: AudioStreamPlayer3D = $AbdulOperable/DoorOpen

func _ready() -> void:
	abdul_operable.entering.connect(open_door)
	abdul_operable.entered.connect(close_door)
	abdul_operable.exiting.connect(open_door)
	abdul_operable.exited.connect(close_door)

func open_door() -> void:
	animation_player.play("open_door", -1, 2.0)
	door_open.play()

func close_door() -> void:
	animation_player.play("close_door", -1, 2.0)
	await get_tree().create_timer(0.5).timeout
	door_close.play()
