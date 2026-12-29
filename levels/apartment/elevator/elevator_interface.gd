extends Control

@export var displaying_level = 0
@export var minimum_floor = 0
@export var maximum_floor = 50
@export var minimum_level = 0
@export var maximum_level = 2

@onready var elevator_button : ElevatorButton = $"ColorRect/GridContainer/1"
@onready var grid_container: GridContainer = $ColorRect/GridContainer
var elevator: Elevator
@onready var elevator_button_sound: AudioStreamPlayer3D = $ElevatorButton

var template_button : ElevatorButton

signal new_job

func _ready() -> void:
	template_button = elevator_button.duplicate()
	elevator_button.queue_free()
	populate_buttons()

func populate_buttons() -> void:
	var generated_numbers = generate_array()
	for floor_value in generated_numbers:
		var new_button = template_button.duplicate()
		new_button.floor_number = floor_value + (displaying_level * 24)
		new_button.is_valid = floor_value + (displaying_level * 24) >= minimum_floor and floor_value + (displaying_level * 24) <= maximum_floor
		new_button.name = str(floor_value)
		new_button.setup(self, elevator_button_sound)
		grid_container.add_child(new_button)
	if Global.level and Global.level.floors_disabled.size() > 0:
		for disabled_floor in Global.level.floors_disabled:
			for button in grid_container.get_children():
				if button.text == str(disabled_floor):
					button.disabled = true

func generate_array() -> Array:
	var result = []
	var start = minimum_floor + 21
	while start >= minimum_floor:
		result.append_array([start, start + 1, start + 2])
		start -= 3
	return result
	
func clear_buttons() -> void:
	for child in grid_container.get_children():
		child.queue_free()

func _on_up_pressed() -> void:
	if displaying_level < maximum_level:
		displaying_level += 1
		clear_buttons()
		populate_buttons()

func _on_down_pressed() -> void:
	if displaying_level > minimum_level:
		displaying_level -= 1
		clear_buttons()
		populate_buttons()
