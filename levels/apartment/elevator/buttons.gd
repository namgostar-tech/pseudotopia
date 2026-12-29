extends OperableInterface

@onready var elevator: Elevator = $"../.."

func _process(delta):
	super._process(delta)
	can_interact = !elevator.in_transit
