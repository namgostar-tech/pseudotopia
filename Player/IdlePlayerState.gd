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
	PLAYER.update_input()

func physics_update(delta): 
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	PLAYER.update_gravity(delta)
	PLAYER.update_velocity(SPEED, ACCELERATION, DECELERATION, delta)
	PLAYER.update_camera(delta)
	PLAYER.update_animations(delta)
	
	if Input.is_action_just_pressed("crouch") and PLAYER.is_on_floor():
		transition.emit("CrouchingPlayerState")
		
	if Input.is_action_just_pressed("jump") and PLAYER.is_on_floor():
		transition.emit("JumpingPlayerState")
	
	if Input.is_action_just_pressed("inventory"):
		transition.emit("InMenuPlayerState", {"menu" : "inventory"})
	
	if !Input.is_action_pressed("ui_place_one"):
		hold_ready = true
	
	if Input.is_action_just_released("eat"):
		PLAYER.can_eat = true
	
	if hold_ready and Input.is_action_just_pressed("ui_place_one") and PLAYER.HAND.get_child_count() > 0 and PLAYER.HAND.get_child(0) is Phone:
		transition.emit("InMenuPlayerState", {"menu" : "phone"})
	
	if Input.is_key_pressed(KEY_Q):
		var APPLE : Drop = load("res://Models/Apple/Apple.tscn").instantiate()
		APPLE.item = load("res://Inventory/Items/Apple.tres")
		PLAYER.INVENTORY_INTERFACE.pick_up(APPLE)
	
	if Input.is_key_pressed(KEY_P):
		var PHONE : Drop = load("res://Models/Phone/Phone.tscn").instantiate()
		PHONE.item = load("res://Inventory/Items/Phone.tres")
		PLAYER.INVENTORY_INTERFACE.pick_up(PHONE)

	if PLAYER.velocity.length() > 0.0 and PLAYER.is_on_floor():
		transition.emit("WalkingPlayerState")
	
