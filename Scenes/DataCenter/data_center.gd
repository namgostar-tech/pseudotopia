class_name DataCenter
extends GameScene

@onready var buildings: Node3D = $Buildings
@onready var cameras: Node3D = $Cameras
@onready var office_door: Door = $Doors/MetalPushDoor3
@onready var work_timer: Timer = $WorkTimer
@onready var pursuit_sentinel: CharacterBody3D = $NavigationRegion3D/ServerRoom/PursuitSentinel
@onready var utility_closet: DarkRoom = $NavigationRegion3D/UtilityCloset
@onready var bathroom: Bathroom = $NavigationRegion3D/Bathroom

@export var elevator : Elevator
@export var workstation : OperableInterface
@export var server_room : ServerRoom
@export var mess : PackedScene

var clocked_in : bool = false
var clocked_in_at : Vector2
var ready_to_check_in_employees : bool = false

var worker_array : Array[Worker]
var workers_to_be_checked_on : Array[Worker]
var worker_to_check : Worker
var has_checked_floor : bool = false
var disabled_cameras : Array[int]

signal worker_terminated(worker_identity)
signal mess_cleaned(floor)

func _ready() -> void:
	super._ready()
	if !Global.night:
		match Global.day:
			Global.DAYS.MONDAY:
				game_time = Vector2(58, 7)
				new_bathroom_mess()
				#TaskManager.create_task_instance("plunge_toilet")
				#TaskManager.create_task_instance("clock_in")
				#TaskManager.create_task_instance("daily_briefing")
				#TaskManager.create_task_instance("check_in_employees")
				#TaskManager.create_task_instance("wait_for_instruction")
				play_time_between_tasks = 25.0
				game_time_between_tasks = 60.0
				instances_between_tasks = 5
	await get_tree().create_timer(0.4).timeout
	for worker in get_tree().get_nodes_in_group("worker"):
		if worker is Worker:
			worker_array.append(worker)
	workers_to_be_checked_on = worker_array
	work_timer.timeout.connect(new_work_task)
	worker_terminated.connect(on_worker_terminated)
	mess_cleaned.connect(cleaned_up_mess)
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
		work_timer.start(play_time_between_tasks / instances_between_tasks)
		office_door.locked = false

func new_check_random_worker_task():
	worker_to_check = workers_to_be_checked_on.pick_random()
	workers_to_be_checked_on.erase(worker_to_check)
	TaskManager.create_task_instance("check_on_employee", {
		"worker_to_check" : worker_to_check
	})
	has_checked_floor = false

func new_server_room_mess():
	var new_mess = mess.duplicate().instantiate()
	new_mess.current_floor = randi_range(2, 130)
	get_tree().root.add_child(new_mess)
	new_mess.global_position = Vector3(17.025, -13.478, -20.83)
	new_mess.global_rotation_degrees.y = 11.6
	
	if utility_closet.stack_of_cones.number_in_stack > 3:
		utility_closet.stack_of_cones.number_in_stack -= 3
		
	if utility_closet.stack_of_signs.number_in_stack > 3:
		utility_closet.stack_of_signs.number_in_stack -= 3
	
	TaskManager.create_task_instance("clean_up_mess_server_room", {
		"current_floor" : new_mess.current_floor
	})

func new_bathroom_mess():
	var new_mess = mess.duplicate().instantiate()
	bathroom.add_child(new_mess)
	var new_mess_transform = bathroom.possible_mess_transforms.pick_random()
	new_mess.global_position = Vector3(new_mess_transform.x, new_mess_transform.y, new_mess_transform.z)
	new_mess.global_rotation_degrees.y = new_mess_transform.w
	
	if utility_closet.stack_of_cones.number_in_stack > 3:
		utility_closet.stack_of_cones.number_in_stack -= 3
		
	if utility_closet.stack_of_signs.number_in_stack > 3:
		utility_closet.stack_of_signs.number_in_stack -= 3
	
	TaskManager.create_task_instance("clean_up_mess_bathroom")

func new_work_task():
	TaskManager.complete_task("wait_for_instruction")
	if !workers_to_be_checked_on.is_empty():
		new_bathroom_mess()
		#new_check_random_worker_task()
	else:
		new_bathroom_mess()
	#get_tree().current_scene.player.NOTIFICATION.task_notify()

func worker_checked(on_task : bool):
	if !on_task:
		pursuit_sentinel.pursuing_employee = worker_to_check
	worker_to_check = null
	TaskManager.create_task_instance("wait_for_instruction")
	TaskManager.complete_task("check_on_employee")
	work_timer.start(play_time_between_tasks / instances_between_tasks)

func cleaned_up_mess(this_mess : Mess):
	TaskManager.create_task_instance("return_utility_items")
	if this_mess.current_floor != 0:
		TaskManager.complete_task("clean_up_mess_server_room")
	elif this_mess.get_parent() is Bathroom:
		TaskManager.complete_task("clean_up_mess_bathroom")
	else:
		print(this_mess.get_parent())
	work_timer.start(play_time_between_tasks / instances_between_tasks)

func on_worker_terminated(worker_id : WorkerIdentity):
	disabled_cameras.append(worker_id.stationed)

func _process(delta: float) -> void:
	super._process(delta)
	buildings.global_position = player.global_position
	if worker_to_check and server_room.current_floor == worker_to_check.worker_identity.stationed and worker_to_check.distance_to_work_station() < 4.0:
		if worker_to_check.is_work_station_in_view() or server_room.player_on_floor:
			has_checked_floor = true

func task_completed(task_instance_id, correctly = true):
	var task_instance = TaskManager.get_task_instance(task_instance_id)
	if task_instance.name == "Clock In":
		clocked_in = true
		clocked_in_at = game_time
		if office_door.open:
			office_door.toggle_door()
		office_door.locked = true
	if task_instance.name == "Watch Daily Briefing":
		ready_to_check_in_employees = true
