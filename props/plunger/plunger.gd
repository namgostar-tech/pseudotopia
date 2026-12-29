class_name Plunger
extends Tool

func use_tool(interactable : Interactable) -> void:
	if interactable is Toilet and interactable.lid_open and interactable.clog_level > 0 and !interactable.animation_player.is_playing():
		animation_player.play("use")
