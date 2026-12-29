class_name ElevatorButton
extends Button

@onready var elevator_interface: Control = $"../../.."
@onready var elevator_button: AudioStreamPlayer3D = $"../../../ElevatorButton"

var floor_number : int
var is_valid : bool = true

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
