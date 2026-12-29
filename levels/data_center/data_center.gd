class_name DataCenter
extends GameScene

@onready var buildings: Node3D = $Buildings
@onready var cameras: Node3D = $Cameras
@onready var office_door: Door = $Doors/MetalPushDoor3
@onready var work_timer: Timer = $WorkTimer
@onready var pursuit_sentinel: CharacterBody3D = $NavigationRegion3D/ServerRoom/PursuitSentinel
@onready var utility_closet: UtilityCloset = $NavigationRegion3D/UtilityCloset
@onready var bathroom: Bathroom = $NavigationRegion3D/Bathroom
@onready var toilet: Toilet = $NavigationRegion3D/Bathroom/Toilet
@onready var navigation_region_3d: NavigationRegion3D = $NavigationRegion3D
@onready var basement: Basement = $NavigationRegion3D/Basement
@onready var workers: Node3D = $Workers
@onready var outside_ambience: RaytracedAudioPlayer3D = $OutsideAmbience
@onready var tuesday_sentinel: CharacterBody3D = $TuesdaySentinel
@onready var wednesday_sentinel: CharacterBody3D = $WednesdaySentinel
@onready var thursday_sentinel: CharacterBody3D = $ThursdaySentinel
@onready var server_work_stations_in_view: Node3D = $ServerWorkStations/ServerWorkStationsInView
@onready var server_work_stations_out_of_view: Node3D = $ServerWorkStations/ServerWorkStationsOutOfView

const WORKER_MESS = preload("res://props/messes/worker_mess.tscn")

@export var elevator : Elevator
@export var workstation : OperableInterface
@export var server_room : ServerRoom
@export var mess : PackedScene
@export var ground_floor_theme : AudioStreamPlayer
@export var server_room_theme : AudioStreamPlayer
@export var basement_theme : AudioStreamPlayer
@export var floppy_disk_item : Item

var possible_stations = [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50]

var clocked_in : bool = false
var clocked_in_at : Vector2
var ready_to_check_in_employees : bool = false
var rand_tasks_to_complete : Array

var worker_array : Array[Worker]
var workers_to_be_checked_on : Array[Worker]
var worker_to_check : Worker
var has_checked_floor : bool = false
var disabled_cameras : Array[int]
var order_of_elimination : Array[bool] = [false, false, false]
var worker_messes : Array
var loop_passive_anxiety = 0.0001

signal worker_terminated(worker_identity)
signal mess_cleaned(floor)

func _ready() -> void:
	super._ready()
	if elevator:
		elevator.player_arrived.connect(_on_elevator_player_arrived)
		elevator.player_departed.connect(_on_elevator_player_departed)
	navigation_region_3d.bake_navigation_mesh()
	Global.night = false
	if !Global.night:
		match Global.day:
			Global.DAYS.MONDAY:
				passive_anxiety = 0.00002
				loop_passive_anxiety = 0.0001
				game_time = Vector2(58, 7)
				tuesday_sentinel.queue_free()
				wednesday_sentinel.queue_free()
				thursday_sentinel.queue_free()
				TaskManager.create_task_instance("clock_in")
				TaskManager.create_task_instance("daily_briefing")
				TaskManager.create_task_instance("check_in_employees")
				TaskManager.create_task_instance("wait_for_instruction")
				rand_tasks_to_complete = shuffle_no_adjacent_duplicates([
					"check_on_employee",
					"check_on_employee",
					"check_on_employee",
					"clean_up_mess_bathroom"])
				order_of_elimination = [false, false, false, false, false]
				instances_between_tasks = rand_tasks_to_complete.size() + 1
				play_time_between_tasks = 180.0
				game_time_between_tasks = find_game_time_between_tasks(60.0 * 9.0)
			Global.DAYS.TUESDAY:
				passive_anxiety = 0.00002
				loop_passive_anxiety = 0.00015
				game_time = Vector2(58, 7)
				wednesday_sentinel.queue_free()
				thursday_sentinel.queue_free()
				TaskManager.create_task_instance("clock_in")
				TaskManager.create_task_instance("daily_briefing")
				TaskManager.create_task_instance("check_in_employees")
				TaskManager.create_task_instance("wait_for_instruction")
				rand_tasks_to_complete = shuffle_no_adjacent_duplicates([
					"check_on_employee",
					"check_on_employee",
					"check_on_employee",
					"check_on_employee",
					"check_on_employee",
					"clean_up_mess_server_room",
					"clean_up_mess_bathroom"
					])
				rand_tasks_to_complete.append("flip_economy_lever")
				order_of_elimination = [false, true, false, false, false]
				instances_between_tasks = rand_tasks_to_complete.size() + 1
				play_time_between_tasks = 240
				game_time_between_tasks = find_game_time_between_tasks(60.0 * 9.0)
			Global.DAYS.WEDNESDAY:
				passive_anxiety = 0.00002
				loop_passive_anxiety = 0.0002
				game_time = Vector2(58, 7)
				thursday_sentinel.queue_free()
				TaskManager.create_task_instance("clock_in")
				TaskManager.create_task_instance("daily_briefing")
				TaskManager.create_task_instance("check_in_employees")
				TaskManager.create_task_instance("wait_for_instruction")
				rand_tasks_to_complete = shuffle_no_adjacent_duplicates([
					"check_on_employee",
					"check_on_employee",
					"check_on_employee",
					"check_on_employee",
					"clean_up_mess_server_room",
					"clean_up_mess_bathroom",
					"clean_up_mess_bathroom",
					"plunge_toilet"])
				order_of_elimination = [false, true, true, false]
				rand_tasks_to_complete.append("flip_economy_lever")
				rand_tasks_to_complete.push_front("clean_up_mess_worker")
				instances_between_tasks = rand_tasks_to_complete.size() + 1
				play_time_between_tasks = 150
				game_time_between_tasks = find_game_time_between_tasks(60.0 * 9.0)
			Global.DAYS.THURSDAY:
				passive_anxiety = 0.00002
				loop_passive_anxiety = 0.00025
				game_time = Vector2(58, 7)
				TaskManager.create_task_instance("clock_in")
				TaskManager.create_task_instance("daily_briefing")
				TaskManager.create_task_instance("check_in_employees")
				TaskManager.create_task_instance("wait_for_instruction")
				rand_tasks_to_complete = shuffle_no_adjacent_duplicates([
					"check_on_employee",
					"check_on_employee",
					"clean_up_mess_server_room",
					"clean_up_mess_bathroom",
					"clean_up_mess_bathroom",
					"plunge_toilet",
					"plunge_toilet"])
				order_of_elimination = [true, true]
				rand_tasks_to_complete.append("flip_economy_lever")
				rand_tasks_to_complete.push_front("clean_up_mess_worker")
				rand_tasks_to_complete.push_front("clean_up_mess_worker")
				instances_between_tasks = rand_tasks_to_complete.size() + 1
				play_time_between_tasks = 120.0
				game_time_between_tasks = find_game_time_between_tasks(60.0 * 9.0)
			Global.DAYS.FRIDAY:
				passive_anxiety = 0.00002
				loop_passive_anxiety = 0.0003
				game_time = Vector2(58, 7)
				TaskManager.create_task_instance("clock_in")
				TaskManager.create_task_instance("daily_briefing")
				TaskManager.create_task_instance("just_hang_out")
				if !player.INVENTORY_INTERFACE.has_floppy_disk():
					if player.INVENTORY_INTERFACE.is_inventory_full():
						player.INVENTORY_INTERFACE.drop_first_or_second_if_first_is_phone()
					player.INVENTORY_INTERFACE.give(floppy_disk_item, 1)
				open_basement()
	await get_tree().create_timer(0.4).timeout
	for worker in get_tree().get_nodes_in_group("worker"):
		if worker is Worker:
			if employees_terminated.keys().has(worker.worker_identity.worker_id):
				worker.queue_free()
				if employees_terminated[worker.worker_identity.worker_id][2] == Global.day:
					var new_worker_mess = WORKER_MESS.duplicate().instantiate()
					new_worker_mess.current_floor = employees_terminated[worker.worker_identity.worker_id][0]
					close_floor(new_worker_mess.current_floor)
					get_tree().root.add_child(new_worker_mess)
					new_worker_mess.global_position = employees_terminated[worker.worker_identity.worker_id][1]
					new_worker_mess.global_position.y = -13.485
					new_worker_mess.global_position.z -= 1.1
					worker_messes.append(new_worker_mess)
					if utility_closet.stack_of_cones.number_in_stack > 3:
						utility_closet.stack_of_cones.number_in_stack -= 3
						utility_closet.stack_of_cones.update_visible_meshes()
						
					if utility_closet.stack_of_signs.number_in_stack > 3:
						utility_closet.stack_of_signs.number_in_stack -= 3
						utility_closet.stack_of_signs.update_visible_meshes()
			else:
				worker_array.append(worker)
	workers_to_be_checked_on = worker_array
	work_timer.timeout.connect(new_work_task)
	worker_terminated.connect(on_worker_terminated)
	mess_cleaned.connect(cleaned_up_mess)
	elevator.initialize(1)
	player.NOTIFICATION.task_notify()
	TaskManager.task_completed.connect(task_completed)

func enter_economy_mode(entering):
	for light : FlourescentLight in get_tree().get_nodes_in_group("light"):
		light.range = light.range / 2.0
		light.max_bright = light.max_bright / 3.0
		if light.min_bright > 0:
			light.min_bright = light.min_bright / 3.0
	TaskManager.create_task_instance("wait_for_instruction")
	TaskManager.complete_task("flip_economy_lever")
	player.add_anxiety(0.2)
	work_timer.start(play_time_between_tasks / instances_between_tasks)

func find_game_time_between_tasks(target_total_time : float):
	var game_time_doing_tasks : float = 0.0
	for task in rand_tasks_to_complete:
		game_time_doing_tasks += TaskManager.task_templates[task]["game_time_effect"]
	return target_total_time - game_time_doing_tasks

func employee_clocked_in(this_worker):
	var all_employees_clocked_in : bool = true
	for worker in get_tree().get_nodes_in_group("worker"):
		if !worker.worker_identity.clocked_in:
			all_employees_clocked_in = false
			break
	if workers.get_children().has(this_worker):
		var last_index := workers.get_child_count() - 1
		if this_worker.get_index() < last_index:
			workers.move_child(this_worker, last_index)
	if all_employees_clocked_in:
		TaskManager.complete_task("check_in_employees")
		work_timer.start(play_time_between_tasks / instances_between_tasks)
		passive_anxiety = loop_passive_anxiety
		office_door.locked = false

func open_basement():
	floors_disabled.erase(0)
	elevator.elevator_interface.clear_buttons()
	elevator.elevator_interface.populate_buttons()

func open_floor(this_floor):
	floors_disabled.erase(this_floor)
	elevator.elevator_interface.clear_buttons()
	elevator.elevator_interface.populate_buttons()

func new_check_random_worker_task():
	worker_to_check = workers_to_be_checked_on.pick_random()
	workers_to_be_checked_on.erase(worker_to_check)
	TaskManager.create_task_instance("check_on_employee", {
		"worker_to_check" : worker_to_check
	})
	has_checked_floor = false

func new_server_room_mess():
	var new_mess = mess.duplicate().instantiate()
	new_mess.current_floor = possible_stations.pick_random()
	get_tree().root.add_child(new_mess)
	var new_position := Vector3(17.025, -13.485, -20.83)
	if randf() < 0.3:
		new_position = server_work_stations_in_view.get_children().pick_random().global_position
	else:
		new_position = server_work_stations_out_of_view.get_children().pick_random().global_position
	new_mess.global_position = new_position + Vector3(0.0, 0.055, -1.34)
	new_mess.global_rotation_degrees.y = 11.6
	
	if utility_closet.stack_of_cones.number_in_stack > 3:
		utility_closet.stack_of_cones.number_in_stack -= 3
		utility_closet.stack_of_cones.update_visible_meshes()
		
	if utility_closet.stack_of_signs.number_in_stack > 3:
		utility_closet.stack_of_signs.number_in_stack -= 3
		utility_closet.stack_of_signs.update_visible_meshes()
	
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
		utility_closet.stack_of_cones.update_visible_meshes()
		
	if utility_closet.stack_of_signs.number_in_stack > 3:
		utility_closet.stack_of_signs.number_in_stack -= 3
		utility_closet.stack_of_signs.update_visible_meshes()
	
	TaskManager.create_task_instance("clean_up_mess_bathroom")

func new_work_task():
	TaskManager.complete_task("wait_for_instruction")
	if rand_tasks_to_complete.size() > 0:
		var new_rand_task_to_complete
		if game_time.y >= 14.0 and rand_tasks_to_complete.has("flip_economy_lever"):
			new_rand_task_to_complete = rand_tasks_to_complete.pop_at(rand_tasks_to_complete.find("flip_economy_lever"))
		else:
			new_rand_task_to_complete = rand_tasks_to_complete.pop_front()
		match new_rand_task_to_complete:
			"check_on_employee":
				if !workers_to_be_checked_on.is_empty():
					new_check_random_worker_task()
				else:
					new_work_task()
			"clean_up_mess_bathroom":
				new_bathroom_mess()
			"clean_up_mess_server_room":
				new_server_room_mess()
			"clean_up_mess_worker":
				var this_worker_mess = worker_messes.pop_front()
				TaskManager.create_task_instance("clean_up_mess_worker", {
					"current_floor" : this_worker_mess.current_floor
				})
				open_floor(this_worker_mess.current_floor)
			"plunge_toilet":
				toilet.clog_toilet()
			"flip_economy_lever":
				TaskManager.create_task_instance("flip_economy_lever")
				open_basement()
	else:
		TaskManager.create_task_instance("clock_out")
	#get_tree().current_scene.player.NOTIFICATION.task_notify()

func worker_checked(on_task : bool):
	if !on_task:
		pursuit_sentinel.pursuing_employee = worker_to_check
	worker_to_check = null
	TaskManager.create_task_instance("wait_for_instruction")
	TaskManager.complete_task("check_on_employee")
	player.add_anxiety(-player.anxiety / 3.0)
	work_timer.start(play_time_between_tasks / instances_between_tasks)

func cleaned_up_mess(this_mess : Mess):
	if !utility_closet.check_stacks() and !this_mess.worker_mess:
		TaskManager.create_task_instance("return_utility_items")
	else:
		TaskManager.create_task_instance("wait_for_instruction")
		player.add_anxiety(-player.anxiety / 3.0)
		work_timer.start(play_time_between_tasks / instances_between_tasks)

	if this_mess.current_floor != 0:
		if this_mess.worker_mess:
			TaskManager.complete_task("clean_up_mess_worker")
		else:
			TaskManager.complete_task("clean_up_mess_server_room")
	elif this_mess.get_parent() is Bathroom:
		TaskManager.complete_task("clean_up_mess_bathroom")

func on_worker_terminated(worker_id : WorkerIdentity):
	var employee = Worker
	for worker in get_tree().get_nodes_in_group("worker"):
		if worker.worker_identity == worker_id:
			employee = worker
	if employee:
		employees_terminated[worker_id.worker_id] = [worker_id.stationed, employee.global_position, (Global.day + 1)]
	disabled_cameras.append(worker_id.stationed)
	close_floor(worker_id.stationed)

func close_floor(this_floor):
	floors_disabled.append(this_floor)
	elevator.elevator_interface.clear_buttons()
	elevator.elevator_interface.populate_buttons()
	possible_stations.erase(this_floor)

func _process(delta: float) -> void:
	super._process(delta)
	if player.global_position.z > 145:
		player.add_anxiety(0.4)
		player.global_position.z -= 45
	buildings.global_position = player.global_position
	if worker_to_check and server_room.current_floor == worker_to_check.worker_identity.stationed and worker_to_check.distance_to_work_station() < 4.0:
		if worker_to_check.is_work_station_in_view() or server_room.player_on_floor:
			has_checked_floor = true
	if elevator.station_floor == 1:
		world_environment.environment.fog_enabled = true
		world_environment.environment.background_energy_multiplier = 0.3
	else:
		world_environment.environment.fog_enabled = false
		world_environment.environment.background_energy_multiplier = 0.0

func task_completed(task_instance_id, correctly = true):
	var task_instance = TaskManager.get_task_instance(task_instance_id)
	if task_instance.name == "Clock In":
		clocked_in = true
		clocked_in_at = game_time
		if office_door.open:
			office_door.toggle_door() 
		office_door.locked = true
		player.add_anxiety(-player.anxiety / 3.0)
	if task_instance.name == "Watch Daily Briefing":
		ready_to_check_in_employees = true
	if task_instance.name == "Return Utility Items":
		TaskManager.create_task_instance("wait_for_instruction")
		player.add_anxiety(-player.anxiety / 3.0)
		work_timer.start(play_time_between_tasks / instances_between_tasks)
	if task_instance.name == "Plunge the Toilet":
		if !utility_closet.check_stacks():
			TaskManager.create_task_instance("return_utility_items")
		else:
			TaskManager.create_task_instance("wait_for_instruction")
			player.add_anxiety(-player.anxiety / 3.0)
			work_timer.start(play_time_between_tasks / instances_between_tasks)
	if task_instance.name == "Watch Daily Briefing" and Global.day == Global.DAYS.FRIDAY:
		passive_anxiety = loop_passive_anxiety
		office_door.locked = false

func shuffle_no_adjacent_duplicates(input_array: Array) -> Array:
	randomize()
	var n := input_array.size()
	if n <= 1:
		return input_array.duplicate()
	
	# Count occurrences
	var counts := {}
	for item in input_array:
		counts[item] = counts.get(item, 0) + 1
	
	# Quick impossibility check: if any count > ceil(n/2), it's impossible
	var max_count := 0
	for c in counts.values():
		if c > max_count:
			max_count = c
	if max_count > ceili(n / 2.0):
		var early_fallback := input_array.duplicate()
		early_fallback.shuffle()
		return early_fallback
	
	# Greedy build with a hard cap on attempts to avoid infinite loops
	var values := counts.keys()
	var output: Array = []
	var attempts := 0
	var max_attempts := n * 4  # generous cap
	
	while output.size() < n and attempts < max_attempts:
		var candidates: Array = []
		for value in values:
			if counts[value] > 0 and (output.size() == 0 or output[-1] != value):
				candidates.append(value)
		
		if candidates.size() == 0:
			# Stuck — bail out to a simple random shuffle
			break
		
		var choice = candidates[randi() % candidates.size()]
		output.append(choice)
		counts[choice] -= 1
		attempts += 1
	
	if output.size() == n:
		return output
	
	# Final fallback: just return a random order
	var fallback := input_array.duplicate()
	fallback.shuffle()
	return fallback

func _on_elevator_player_arrived(station_floor: int) -> void:
	match station_floor:
		1:
			ground_floor_theme.play()
			basement_theme.stop()
			server_room_theme.stop()
		0:
			ground_floor_theme.stop()
			basement_theme.play()
			server_room_theme.stop()
		_:
			ground_floor_theme.stop()
			basement_theme.stop()
			server_room_theme.play()
	_fade_music_delay_dry(1.0)


func _on_elevator_player_departed() -> void:
	_fade_music_delay_dry(0.0)


func _fade_music_delay_dry(target_dry: float) -> void:
	var music_bus := AudioServer.get_bus_index("Music")
	if music_bus < 0 or AudioServer.get_bus_effect_count(music_bus) <= 0:
		return
	var delay_effect := AudioServer.get_bus_effect(music_bus, 0)
	var dry_tween := get_tree().create_tween()
	dry_tween.tween_property(delay_effect, "dry", target_dry, 2.0)


func end_game():
	await get_tree().create_timer(3).timeout
	get_tree().change_scene_to_file(LevelRegistry.THE_END)
