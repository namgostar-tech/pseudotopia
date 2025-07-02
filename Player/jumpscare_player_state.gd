class_name JumpscarePlayerState
extends PlayerMovementState

func enter(argument = null) -> void:
	super.enter(argument)
	PLAYER.current_state = PLAYER.JUMPSCARE
	PLAYER.can_interact = false
