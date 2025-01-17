extends Node3D

@onready var abdul_operable: Operable = $AbdulOperable
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready():
	abdul_operable.entering.connect(open_door)
	abdul_operable.entered.connect(close_door)
	abdul_operable.exiting.connect(open_door)
	abdul_operable.exited.connect(close_door)

func open_door():
	animation_player.play("open_door", -1, 2.0)

func close_door():
	animation_player.play("close_door", -1, 2.0)
