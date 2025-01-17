class_name InMenuPlayerState
extends PlayerMovementState

var arg : String
var operable : Operable

@export var SPEED: float = 5.0
@export var ACCELERATION : float = 0.1
@export var DECELERATION : float = 0.25

func enter(argument = null) -> void:
	super.enter(argument)
	arg = argument["menu"]
	if argument.has("operable"):
		operable = argument["operable"]
	PLAYER.current_state = PLAYER.IN_MENU
	#ANIMATION_TREE["parameters/Blend3/blend_amount"] = -1
	PLAYER.can_interact = false
	PLAYER.can_eat = false
	match arg:
		"inventory":
			PLAYER.INVENTORY_INTERFACE.enable()
			match PLAYER.HAND.get_child_count():
				1:
					PLAYER.INVENTORY_INTERFACE.pick_up(PLAYER.HAND.get_child(0))
				2:
					PLAYER.INVENTORY_INTERFACE.pick_up(PLAYER.HAND.get_child(0))
					PLAYER.HAND.get_child(1).queue_free()
		"phone":
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func exit(argument = null):
	super.exit(argument)
	match arg:
		"inventory":
			PLAYER.INVENTORY_INTERFACE.disable()
		"phone":
			PLAYER.looking_at_phone = false
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	operable = null
	
func physics_update(delta):
	if !operable:
		PLAYER.update_gravity(delta)
		PLAYER.update_velocity(SPEED, ACCELERATION, DECELERATION, delta)
		PLAYER.update_animations(delta)
	PLAYER.velocity.x = 0
	PLAYER.velocity.z = 0
	
	match arg:
		"inventory":
			if Input.is_action_just_pressed("inventory"):
				if operable:
					PLAYER.STATE_MACHINE.on_child_transition("OperatingPlayerState", {"operable" : operable, "enter_duration" : 0.0})
				else:
					transition.emit("IdlePlayerState")
		"phone":
			PLAYER.looking_at_phone = true
			if !operable:
				PLAYER.update_camera(delta)
			if Input.is_action_just_pressed("ui_place_one"):
				if operable:
					PLAYER.STATE_MACHINE.on_child_transition("OperatingPlayerState", {"operable" : operable, "enter_duration" : 0.0})
				else:
					transition.emit("IdlePlayerState")
