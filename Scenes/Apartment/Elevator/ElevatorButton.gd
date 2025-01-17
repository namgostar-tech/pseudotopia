class_name ElevatorButton
extends Button

@onready var elevator_interface: Control = $"../../.."

var floor : int
var is_valid : bool = true

func _ready() -> void:
	if is_valid:
		text = str(floor)
	else:
		text = ""
		disabled = true
		mouse_filter = MOUSE_FILTER_IGNORE

func _pressed() -> void:
	elevator_interface.elevator.target_floor = floor
	elevator_interface.new_job.emit(floor)
	release_focus()
