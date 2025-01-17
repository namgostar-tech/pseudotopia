class_name IdlePlayerState
extends PlayerMovementState

@export var SPEED: float = 5.0
@export var ACCELERATION : float = 0.1
@export var DECELERATION : float = 0.25

var hold_ready : bool = false

func enter(argument = null) -> void:
	super.enter(argument)
	PLAYER.current_state = PLAYER.IDLE
	PLAYER.can_interact = true
	#ANIMATION_TREE["parameters/TimeScale/scale"] = 0.0
	hold_ready = false

func update(delta):
	if !Dialogic.current_timeline:
		PLAYER.update_input()
		PLAYER.update_camera(delta)

func physics_update(delta):
	if !Dialogic.current_timeline:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		PLAYER.update_gravity(delta)
		PLAYER.update_velocity(SPEED, ACCELERATION, DECELERATION, delta)

		PLAYER.update_animations(delta)
		
		if Input.is_action_just_pressed("crouch") and PLAYER.is_on_floor():
			transition.emit("CrouchingPlayerState")
			
		if Input.is_action_just_pressed("jump") and PLAYER.is_on_floor():
			transition.emit("JumpingPlayerState")
		
		if Input.is_action_just_pressed("inventory"):
			transition.emit("InMenuPlayerState", {"menu" : "inventory"})

		if hold_ready and Input.is_action_just_pressed("ui_place_one") and PLAYER.HAND.get_child_count() > 0 and PLAYER.HAND.get_child(0) is Phone:
			transition.emit("InMenuPlayerState", {"menu" : "phone"})
		
		if !Input.is_action_pressed("ui_place_one"):
			hold_ready = true
		
		if Input.is_action_just_released("eat"):
			PLAYER.can_eat = true

		if PLAYER.velocity.length() > 0.0 and PLAYER.is_on_floor():
			transition.emit("WalkingPlayerState")
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
