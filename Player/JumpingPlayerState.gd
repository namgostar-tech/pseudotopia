class_name JumpingPlayerState
extends PlayerMovementState

@export var SPEED : float = 6.0
@export var ACCELERATION : float = 0.1
@export var DECELERATION : float = 0.25
@export var JUMP_VELOCITY : float = 4.5
@export_range(0.5, 1.0, 0.1) var INPUT_MULTIPLIER : float = 0.85

func enter(argument = null) -> void:
	super.enter(argument)
	PLAYER.current_state = PLAYER.JUMPING
	#ANIMATION_TREE["parameters/TimeScale/scale"] = 0.0
	PLAYER.velocity.y += JUMP_VELOCITY
	PLAYER.can_interact = false
	PLAYER.can_eat = false

func update(delta):
	PLAYER.update_input()

func physics_update(delta):
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	PLAYER.update_gravity(delta)
	PLAYER.update_velocity(SPEED * INPUT_MULTIPLIER, ACCELERATION, DECELERATION, delta)
	PLAYER.update_camera(delta)
	PLAYER.update_animations(delta)
	
	if PLAYER.is_on_floor():
		transition.emit("IdlePlayerState")
		
	if Input.is_action_just_pressed("inventory"):
		transition.emit("InMenuPlayerState", {"menu" : "inventory"})
	
	if Input.is_action_just_pressed("ui_place_one") and PLAYER.HAND.get_child_count() > 0 and PLAYER.HAND.get_child(0) is Phone:
		transition.emit("InMenuPlayerState", {"menu" : "phone"})
	
