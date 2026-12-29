extends OperableInterface

var elevator: Elevator

func _process(delta):
	super._process(delta)
	if elevator:
		can_interact = !elevator.in_transit
