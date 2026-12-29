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
		DataCenterDaySetup.configure_day(self)
	await get_tree().create_timer(0.4).timeout
	worker_array = DataCenterDaySetup.collect_active_workers_and_spawn_messes(self)
	workers_to_be_checked_on = worker_array
	work_timer.timeout.connect(new_work_task)
	worker_terminated.connect(on_worker_terminated)
	mess_cleaned.connect(cleaned_up_mess)
	elevator.initialize(1)
	player.NOTIFICATION.task_notify()
	TaskManager.task_completed.connect(task_completed)

func enter_economy_mode(entering) -> void:
	DataCenterDaySetup.enter_economy_mode(self, entering)

func find_game_time_between_tasks(target_total_time : float) -> float:
	return DataCenterTasks.find_game_time_between_tasks(self, target_total_time)

func employee_clocked_in(this_worker) -> void:
	DataCenterTasks.employee_clocked_in(self, this_worker)

func open_basement() -> void:
	DataCenterDaySetup.open_basement(self)

func open_floor(this_floor) -> void:
	DataCenterDaySetup.open_floor(self, this_floor)

func new_check_random_worker_task() -> void:
	DataCenterTasks.new_check_random_worker_task(self)

func new_server_room_mess() -> void:
	DataCenterMesses.new_server_room_mess(self)

func new_bathroom_mess() -> void:
	DataCenterMesses.new_bathroom_mess(self)

func new_work_task() -> void:
	DataCenterTasks.new_work_task(self)

func worker_checked(on_task : bool) -> void:
	DataCenterTasks.worker_checked(self, on_task)

func cleaned_up_mess(this_mess : Mess) -> void:
	DataCenterMesses.cleaned_up_mess(self, this_mess)

func on_worker_terminated(worker_id : WorkerIdentity) -> void:
	var employee = Worker
	for worker in get_tree().get_nodes_in_group("worker"):
		if worker.worker_identity == worker_id:
			employee = worker
	if employee:
		employees_terminated[worker_id.worker_id] = [worker_id.stationed, employee.global_position, (Global.day + 1)]
	disabled_cameras.append(worker_id.stationed)
	close_floor(worker_id.stationed)

func close_floor(this_floor) -> void:
	DataCenterDaySetup.close_floor(self, this_floor)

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

func task_completed(task_instance_id, correctly = true) -> void:
	DataCenterTasks.task_completed(self, task_instance_id, correctly)

func shuffle_no_adjacent_duplicates(input_array: Array) -> Array:
	return DataCenterTasks.shuffle_no_adjacent_duplicates(input_array)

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


func end_game() -> void:
	await get_tree().create_timer(3).timeout
	get_tree().change_scene_to_file(LevelRegistry.THE_END)
