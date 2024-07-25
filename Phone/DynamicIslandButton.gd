class_name DynamicIslandButton
extends Control

@onready var phone_os = $"../../.."
@onready var dynamic_island = $"../.."

var alpha : float = 1.0

func _process(delta):
	modulate = Color(1.0, 1.0, 1.0, alpha)
