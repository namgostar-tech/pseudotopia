class_name WalkingPlayerState
extends PlayerMovementState

@export var SPEED: float = 5.0
@export var ACCELERATION : float = 0.1
@export var DECELERATION : float = 0.25
@export var TOP_ANIM_SPEED : float = 2.2

func enter(argument = null) -> void:
	super.enter(argument)
	PLAYER.current_state = PLAYER.WALKING
	PLAYER.can_interact = true
	PLAYER.can_eat = true
	
func update(delta):
	PLAYER.update_input()
	PLAYER.update_camera(delta)

func physics_update(delta):
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	PLAYER.update_gravity(delta)
	PLAYER.update_velocity(SPEED, ACCELERATION, DECELERATION, delta)
	
	PLAYER.update_animations(delta)
	
	set_animation_speed(SPEED, PLAYER.velocity.length(), TOP_ANIM_SPEED)
	
	if PLAYER.velocity.length() == 0.0:
		transition.emit("IdlePlayerState")
	
	if Input.is_action_pressed("sprint") and PLAYER.is_on_floor():
		transition.emit("SprintingPlayerState")
	
	if Input.is_action_just_pressed("crouch") and PLAYER.is_on_floor():
		transition.emit("CrouchingPlayerState")
	
	if (Input.is_action_just_pressed("jump")) and PLAYER.is_on_floor():
		transition.emit("JumpingPlayerState")
	
	if Input.is_action_just_pressed("inventory"):
		transition.emit("InMenuPlayerState", {"menu" : "inventory"})
	
	if Input.is_action_just_pressed("ui_place_one") and PLAYER.HAND.get_child_count() > 0 and PLAYER.HAND.get_child(0) is Phone:
		transition.emit("InMenuPlayerState", {"menu" : "phone"})
	
