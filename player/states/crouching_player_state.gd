class_name CrouchingPlayerState
extends PlayerMovementState

@export var SPEED : float = 3.0
@export var ACCELERATION : float = 0.1
@export var DECELERATION : float = 0.25
@export_range(1, 6, 0.1) var CROUCH_SPEED : float = 4.0

var CROUCH_SHAPECAST : ShapeCast3D:
	get:
		return PLAYER.CROUCH_SHAPECAST as ShapeCast3D if PLAYER else null

func enter(argument = null) -> void:
	super.enter(argument)
	ANIMATION_PLAYER.play("Crouch", -1.0, CROUCH_SPEED)
	PLAYER.current_state = PLAYER.CROUCHING
	PLAYER.can_interact = false
	PLAYER.can_eat = true

func update(delta) -> void:
	PLAYER.update_input()
	PLAYER.update_camera(delta)

func physics_update(delta) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	PLAYER.update_gravity(delta)
	PLAYER.update_velocity(SPEED, ACCELERATION, DECELERATION, delta)
	
	if Input.is_action_just_released("crouch"):
		uncrouch()

func uncrouch() -> void:
	if CROUCH_SHAPECAST.is_colliding() == false and Input.is_action_pressed("crouch") == false:
		ANIMATION_PLAYER.play("Crouch", -1.0, -CROUCH_SPEED * 1.5, true)
		if ANIMATION_PLAYER.is_playing():
			await ANIMATION_PLAYER.animation_finished
		transition.emit("IdlePlayerState")
	elif CROUCH_SHAPECAST.is_colliding() == true:
		await get_tree().create_timer(0.1).timeout
		uncrouch()
