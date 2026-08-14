## Base class for operable/sit-down interactive objects (e.g. computer desks, driving seats).
##
## Transitions the player state machine into OperatingPlayerState, locking movement
## and aligning player camera view with LOOK_FROM anchor.
class_name Operable
extends Interactable

## Camera anchor node to align player view when operating.
@export var LOOK_FROM: Node3D

## Optional custom field of view when seated/operating.
@export var custom_fov: float = 0.0

## Tween transition duration when entering operation state.
@export var enter_duration: float = 0.5

## Tween transition duration when exiting operation state.
@export var exit_duration: float = 0.5

## Allow player to open pause/inventory menus while operating.
@export var can_enter_menus: bool = false

## Allow player to use held items while operating.
@export var can_use_items: bool = false

## Enables operation interactivity.
@export var operating: bool = true

## Emitted when player begins entering operation mode.
signal entering
## Emitted when player finishes camera transition into operation mode.
signal entered
## Emitted when player begins exiting operation mode.
signal exiting
## Emitted when player finishes camera transition back to standard movement.
signal exited

func interact() -> void:
	super.interact()
	if not operating or not PLAYER or not PLAYER.STATE_MACHINE:
		return
	var current_state = PLAYER.STATE_MACHINE.CURRENT_STATE
	if not (current_state is CrouchingPlayerState) and \
	   not (current_state is ClimbingPlayerState) and \
	   not (current_state is JumpingPlayerState) and \
	   not (current_state is OperatingPlayerState):
		PLAYER.STATE_MACHINE.on_child_transition("OperatingPlayerState", {
			"operable": self,
			"enter_duration": enter_duration,
			"exit_duration": exit_duration
		})

