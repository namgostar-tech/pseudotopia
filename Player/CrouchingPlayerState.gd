class_name CrouchingPlayerState
extends PlayerMovementState

@export var SPEED : float = 3.0
@export var ACCELERATION : float = 0.1
@export var DECELERATION : float = 0.25
@export_range(1, 6, 0.1) var CROUCH_SPEED : float = 4.0

@onready var CROUCH_SHAPECAST : ShapeCast3D = $"../../ShapeCast3D"

func enter(argument = null) -> void:
	#ANIMATION_TREE["parameters/Blend3/blend_amount"] = -1
	ANIMATION_PLAYER.play("Crouch", -1.0, CROUCH_SPEED)
	PLAYER.current_state = PLAYER.CROUCHING
	PLAYER.can_interact = false
	PLAYER.can_eat = true

func physics_update(delta):
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	PLAYER.update_gravity(delta)
	PLAYER.update_input(SPEED, ACCELERATION, DECELERATION)
	PLAYER.update_velocity(delta)
	PLAYER.update_camera(delta)
	PLAYER.update_animations(delta)
	
	if Input.is_action_just_released("crouch"):
		uncrouch()

func uncrouch():
	if CROUCH_SHAPECAST.is_colliding() == false and Input.is_action_pressed("crouch") == false:
		ANIMATION_PLAYER.play("Crouch", -1.0, -CROUCH_SPEED * 1.5, true)
		if ANIMATION_PLAYER.is_playing():
			await ANIMATION_PLAYER.animation_finished
		transition.emit("IdlePlayerState")
	elif CROUCH_SHAPECAST.is_colliding() == true:
		await get_tree().create_timer(0.1).timeout
		uncrouch()
