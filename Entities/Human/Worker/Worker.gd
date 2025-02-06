class_name Worker
extends Entity

enum STATE {WALKING_TO_CHECK_IN,
	WAITING_TO_CHECK_IN,
	WALKING_TO_ELEVATOR,
	LEAVING}

var state = STATE.WALKING_TO_CHECK_IN

@export var worker_identity : WorkerIdentity

func _ready() -> void:
	super._ready()

func interact():
	Dialogic.VAR.worker_id = worker_identity.worker_id
	Dialogic.start("share_id")
