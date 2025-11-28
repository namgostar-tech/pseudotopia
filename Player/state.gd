class_name State
extends Node

signal transition(new_state_name: StringName)
signal entered
signal exited

var state_args : Dictionary

func enter(argument = null) -> void:
	add_arg_to_dict(argument)
	entered.emit()

func exit(argument = null) -> void:
	add_arg_to_dict(argument)
	exited.emit()

func add_arg_to_dict(argument) -> void:
	if argument:
		for arg in argument.keys():
			if argument[arg] is Node:
				state_args[arg] = argument[arg].get_path()
			else:
				state_args[arg] = argument[arg]

func update(delta: float) -> void:
	pass

func physics_update(delta: float) -> void:
	pass
