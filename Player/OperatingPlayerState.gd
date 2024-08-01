class_name OperatingPlayerState
extends PlayerMovementState

var OPERABLE : Operable
var entering : bool = true

func enter(argument = null) -> void:
	super.enter(argument)
	PLAYER.current_state = PLAYER.OPERATING
	#ANIMATION_TREE["parameters/Blend3/blend_amount"] = -1
	OPERABLE = argument["operable"]
	if !state_args.has("initial_position"):
		state_args["initial_position"] = PLAYER.CAMERA_CONTROLLER.position
	if !state_args.has("initial_rotation"):
		state_args["initial_rotation"] = PLAYER.CAMERA_CONTROLLER.rotation
	PLAYER.can_interact = false
	PLAYER.can_eat = false
	entering = true
	
func exit(argument = null):
	PLAYER.CAMERA_CONTROLLER.position = state_args["initial_position"]
	PLAYER.CAMERA_CONTROLLER.rotation = state_args["initial_rotation"]
	state_args = {}
	
func physics_update(delta):
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	PLAYER.update_animations(delta)
	PLAYER.velocity = Vector3.ZERO
	move_camera(entering, delta)
	
	if Input.is_action_just_pressed("jump"):
		entering = false

func move_camera(entering : bool, delta):
	if entering:
		PLAYER.CAMERA_CONTROLLER.global_position = lerp(PLAYER.CAMERA_CONTROLLER.global_position, OPERABLE.LOOK_FROM.global_position, delta * 5)
		PLAYER.CAMERA_CONTROLLER.global_rotation = lerp(PLAYER.CAMERA_CONTROLLER.global_rotation, OPERABLE.LOOK_FROM.global_rotation, delta * 5)
	else:
		PLAYER.CAMERA_CONTROLLER.position = lerp(PLAYER.CAMERA_CONTROLLER.position, state_args["initial_position"], delta * 10)
		PLAYER.CAMERA_CONTROLLER.rotation = lerp(PLAYER.CAMERA_CONTROLLER.rotation, state_args["initial_rotation"], delta * 10)
		if PLAYER.CAMERA_CONTROLLER.position.distance_to(state_args["initial_position"]) < 0.01:
			transition.emit("IdlePlayerState")
