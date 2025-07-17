class_name Application
extends Control

@onready var desktop_os: DesktopOS = $"../../../.."

@export var persistant : bool = false
@export var default_size : Vector2
@export var default_pos : Vector2
@export var min_size : Vector2
@export var max_size : Vector2 = Vector2.ZERO
@export var can_maximize : bool = true
