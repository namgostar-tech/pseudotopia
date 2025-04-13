extends GameScene

@onready var buildings: Node3D = $Buildings
@onready var cameras: Node3D = $Cameras
@onready var office_door: Door = $Doors/MetalPushDoor3
@onready var work_timer: Timer = $WorkTimer

@export var elevator : Elevator
@export var workstation : OperableInterface
@export var server_room : ServerRoom

var clocked_in : bool = false
var clocked_in_at : Vector2

var worker_array : Array[Worker]
var workers_to_be_checked_on : Array[Worker]

func _ready() -> void:
	super._ready()
	if !Global.night:
		match Global.day:
			Global.DAYS.MONDAY:
				game_time = Vector2(58, 7)
				TaskManager.create_task_instance("clock_in")
				TaskManager.create_task_instance("check_in_employees")
				TaskManager.create_task_instance("wait_for_instruction")
	await get_tree().create_timer(0.4).timeout
	for worker in get_tree().get_nodes_in_group("worker"):
		if worker is Worker:
			worker_array.append(worker)
	workers_to_be_checked_on = worker_array
	work_timer.timeout.connect(new_work_task)
	elevator.initialize(1)
	player.NOTIFICATION.task_notify()
	TaskManager.task_completed.connect(task_completed)

func employee_clocked_in():
	var all_employees_clocked_in : bool = true
	for worker in get_tree().get_nodes_in_group("worker"):
		if !worker.worker_identity.clocked_in:
			all_employees_clocked_in = false
			break
	if all_employees_clocked_in:
		TaskManager.complete_task("check_in_employees")
		TaskManager.complete_task("wait_for_instruction")
		work_timer.start()
		office_door.locked = false

func new_work_task():
	var worker_to_check = workers_to_be_checked_on.pick_random()
	workers_to_be_checked_on.erase(worker_to_check)
	TaskManager.create_task_instance("check_on_employee", {
		"worker_to_check" : worker_to_check
	})

func _process(delta: float) -> void:
	super._process(delta)
	buildings.global_position = player.global_position

func task_completed(task_instance_id, correctly = true):
	var task_instance = TaskManager.get_task_instance(task_instance_id)
	if task_instance.name == "Clock In":
		clocked_in = true
		clocked_in_at = game_time
		if office_door.open:
			office_door.toggle_door()
		office_door.locked = true
