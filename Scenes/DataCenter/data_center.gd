extends GameScene

@onready var buildings: Node3D = $Buildings
@onready var cameras: Node3D = $Cameras

@export var elevator : Elevator
@export var workstation : OperableInterface
@export var server_room : ServerRoom

var clocked_in : bool = false
var clocked_in_at : Vector2

func _ready() -> void:
	super._ready()
	if !Global.night:
		match Global.day:
			Global.DAYS.MONDAY:
				game_time = Vector2(58, 7)
				TaskManager.create_task_instance("clock_in")
				TaskManager.create_task_instance("check_in_employees")
	await get_tree().create_timer(0.4).timeout
	elevator.initialize(1)
	player.NOTIFICATION.task_notify()

func _process(delta: float) -> void:
	super._process(delta)
	buildings.global_position = player.global_position
