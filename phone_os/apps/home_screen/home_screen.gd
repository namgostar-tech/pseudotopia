class_name HomeScreen
extends Control

@onready var grid_container: GridContainer = $GridContainer

var phone_os: OperatingSystem

func _ready() -> void:
	for child in grid_container.get_children():
		if child is AppButton:
			child.home_screen = self
