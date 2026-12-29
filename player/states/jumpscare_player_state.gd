class_name JumpscarePlayerState
extends PlayerMovementState

@export var jumpscare: AudioStreamPlayer3D
@export var basement_fall_sound: AudioStreamPlayer3D

var already_played_sound : bool = false

func enter(argument = null) -> void:
	super.enter(argument)
	PLAYER.current_state = PLAYER.JUMPSCARE
	PLAYER.can_interact = false
	if jumpscare and !jumpscare.playing and !already_played_sound:
		if PLAYER.fall_in_basement and !basement_fall_sound.playing:
			basement_fall_sound.play()
		else:
			jumpscare.play()
		already_played_sound = true
