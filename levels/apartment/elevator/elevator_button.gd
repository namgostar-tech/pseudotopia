class_name ElevatorButton
extends Button

var elevator_interface: Control
var elevator_button: AudioStreamPlayer3D

var floor_number : int
var is_valid : bool = true

func setup(p_interface: Control, p_sound: AudioStreamPlayer3D) -> void:
	elevator_interface = p_interface
	elevator_button = p_sound

func _ready() -> void:
	if is_valid:
		text = str(floor_number)
	else:
		text = ""
		disabled = true
		mouse_filter = MOUSE_FILTER_IGNORE

func _pressed() -> void:
	elevator_interface.elevator.target_floor = floor_number
	elevator_interface.new_job.emit(floor_number)
	release_focus()
	elevator_button.play()
