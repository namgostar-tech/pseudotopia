class_name ClimbingPlayerState
extends PlayerMovementState

@export var SPEED : float = 0.4

var LADDER : Climbable
var progress : float = 1.0

func enter(argument = null) -> void:
	super.enter(argument)
	PLAYER.current_state = PLAYER.CLIMBING
	LADDER = argument["ladder"]
	LADDER.PATH_FOLLOW.progress = LADDER.PATH.curve.get_closest_offset(PLAYER.global_position - Vector3(0, 1.5, 0))
	progress = LADDER.PATH_FOLLOW.progress_ratio
	PLAYER.can_interact = false
	PLAYER.can_eat = false

func process(delta) -> void:
	PLAYER.update_camera(delta)
	
func physics_update(delta) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	PLAYER.global_position = lerp(PLAYER.global_position, LADDER.PATH_FOLLOW.global_position, delta * 10)
	
	if Input.is_action_pressed("move_forward"):
		climb(1, delta)
	elif Input.is_action_pressed("move_backward"):
		climb(-1, delta)
		
func climb(updown : float, delta) -> void:
	if progress <= 1.0 and progress >= 0.0:
		LADDER.PATH_FOLLOW.progress_ratio = progress
		var looking_back = abs(LADDER.basis.y.dot(PLAYER.rotation)) > 1.5
		progress += delta * updown * SPEED * ((-2 * int(looking_back)) + 1)
	else:
		progress = 0.0
		LADDER.PATH_FOLLOW.progress_ratio = progress
		transition.emit("IdlePlayerState")
