class_name SprintingPlayerState
extends PlayerMovementState

@export var SPEED: float = 7.0
@export var ACCELERATION : float = 0.1
@export var DECELERATION : float = 0.25
@export var TOP_ANIM_SPEED : float = 3.0

func enter(argument = null) -> void:
	super.enter(argument)
	PLAYER.current_state = PLAYER.SPRINTING
	PLAYER.can_interact = true
	PLAYER.can_eat = true

func update(delta):
	PLAYER.update_input()

func physics_update(delta):
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	PLAYER.update_gravity(delta)
	PLAYER.update_velocity(SPEED, ACCELERATION, DECELERATION, delta)
	PLAYER.update_camera(delta)
	PLAYER.update_animations(delta)
	
	set_animation_speed(SPEED, PLAYER.velocity.length(), TOP_ANIM_SPEED)
	
	if Input.is_action_just_released("sprint"):
		transition.emit("WalkingPlayerState")
	
	if Input.is_action_just_pressed("crouch") and PLAYER.is_on_floor():
		transition.emit("CrouchingPlayerState")
	
	if Input.is_action_just_pressed("jump") and PLAYER.is_on_floor():
		transition.emit("JumpingPlayerState")
	
	if Input.is_action_just_pressed("inventory"):
		transition.emit("InMenuPlayerState", {"menu" : "inventory"})
	
	if Input.is_action_just_pressed("ui_place_one") and PLAYER.HAND.get_child_count() > 0 and PLAYER.HAND.get_child(0) is Phone:
		transition.emit("InMenuPlayerState", {"menu" : "phone"})
