## Abstract base class for all player state machine states.
class_name State
extends Node

## Emitted to request state machine transition to new_state_name.
signal transition(new_state_name: StringName)
## Emitted upon entering this state.
signal entered
## Emitted upon exiting this state.
signal exited

## Payload arguments passed to this state upon transition.
var state_args: Dictionary = {}

## Called when transitioning into this state.
func enter(argument = null) -> void:
	add_arg_to_dict(argument)
	entered.emit()

## Called when transitioning out of this state.
func exit(argument = null) -> void:
	add_arg_to_dict(argument)
	exited.emit()

## Serializes argument payloads safely.
func add_arg_to_dict(argument) -> void:
	if argument is Dictionary:
		for arg in argument.keys():
			if argument[arg] is Node:
				state_args[arg] = argument[arg].get_path()
			else:
				state_args[arg] = argument[arg]

## Frame-rate dependent update hook.
func update(_delta: float) -> void:
	pass

## Physics tick update hook.
func physics_update(_delta: float) -> void:
	pass

