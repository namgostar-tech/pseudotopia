class_name Worker
extends Entity

enum STATE {WALKING_TO_CHECK_IN,
	WAITING_TO_CHECK_IN,
	WALKING_TO_ELEVATOR,
	LEAVING}

var state = STATE.WALKING_TO_CHECK_IN

var stationed_on_floor : int

@export var worker_identity : WorkerIdentity

func _ready() -> void:
	super._ready()
	stationed_on_floor = randi_range(2, 130)
