## Finite State Machine orchestrating player locomotion and interaction states.
class_name StateMachine
extends Node

## The currently active State node.
@export var CURRENT_STATE: State

## Dictionary of child states keyed by node name.
var states: Dictionary = {}

func _ready() -> void:
	for child in get_children():
		if child is State:
			states[child.name] = child
			child.transition.connect(on_child_transition)
		else:
			push_warning("State machine contains incompatible child node")
	await owner.ready
	if CURRENT_STATE:
		CURRENT_STATE.enter()

func _process(delta: float) -> void:
	if CURRENT_STATE:
		CURRENT_STATE.update(delta)
		if Global.debug:
			Global.debug.add_property("Current State", CURRENT_STATE.name, 1)

func _physics_process(delta: float) -> void:
	if CURRENT_STATE:
		CURRENT_STATE.physics_update(delta)

## Transitions from CURRENT_STATE to new_state_name, passing optional argument payload.
func on_child_transition(new_state_name: StringName, argument = null) -> void:
	var new_state: State = states.get(new_state_name)
	if new_state != null:
		if CURRENT_STATE:
			CURRENT_STATE.exit(argument)
		new_state.enter(argument)
		CURRENT_STATE = new_state
	else:
		push_warning("State does not exist: %s" % new_state_name)

