class_name Tool
extends Drop

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready():
	super._ready()
	if PLAYER:
		PLAYER.INTERACTION_RAY.interaction.connect(use_tool)

func use_tool(interactable : Interactable):
	pass
