class_name Mop
extends Tool

func use_tool(interactable : Interactable):
	if interactable is Puddle:
		animation_player.play("use")
