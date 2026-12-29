class_name Tool
extends Drop

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	super._ready()
	if PLAYER:
		PLAYER.INTERACTION_RAY.interaction.connect(use_tool)

func use_tool(interactable : Interactable) -> void:
	pass
