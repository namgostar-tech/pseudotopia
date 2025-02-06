extends GameScene

@onready var buildings: Node3D = $Buildings
@onready var cameras: Node3D = $Cameras
@onready var office_door: Door = $Doors/MetalPushDoor3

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
	TaskManager.task_completed.connect(task_completed)

func _process(delta: float) -> void:
	super._process(delta)
	buildings.global_position = player.global_position

func task_completed(task_instance_id, correctly = true):
	var task_instance = TaskManager.get_task_instance(task_instance_id)
	if task_instance.name == "Clock In":
		if office_door.open:
			office_door.toggle_door()
		office_door.locked = true
