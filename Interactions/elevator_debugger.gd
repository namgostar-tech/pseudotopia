extends Interactable

@export var vertical_change : float = 5.0

func interact():
	super.interact()
	PLAYER.global_position.y += vertical_change
