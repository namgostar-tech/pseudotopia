extends GameScene

@export var phone_item : Item

@onready var your_floor: Node3D = $YourFloor
@onready var main_hallway: Node3D = $YourFloor/MainHallway
@onready var left_hallway: Node3D = $YourFloor/LeftHallway
@onready var right_hallway: Node3D = $YourFloor/RightHallway
@onready var ground_floor: Node3D = $GroundFloor
@onready var ground_floor_left_hallway: Node3D = $GroundFloor/LeftHallway
@onready var ground_floor_right_hallway: Node3D = $GroundFloor/RightHallway
@onready var your_floor_area: Area3D = $YourFloor/Area3D
@onready var ground_floor_area: Area3D = $GroundFloor/Area3D
@onready var building: MeshInstance3D = $Outside/Building
@onready var building_inside: MeshInstance3D = $Outside/Building/BuildingInside
@onready var apartment_area: Area3D = $YourFloor/Apartment/Area3D
@onready var buildings: Node3D = $Buildings
@onready var foldout: Operable = $YourFloor/Apartment/Foldout
@onready var elevator: Elevator = $Elevator
@onready var morning_start: Node3D = $MorningStart
@onready var night_start: Node3D = $NightStart

func _ready():
	super._ready()
	if !Global.night:
		match Global.day:
			Global.DAYS.MONDAY:
				game_time = Vector2(30, 7)
				player.global_position = morning_start.global_position
				player.STATE_MACHINE.on_child_transition("OperatingPlayerState", {"operable" : foldout, "enter_duration" : 0.01, "exit_duration" : 5})
				player.INVENTORY_INTERFACE.give(phone_item, 1)
				player.balance = 100
				TaskManager.create_task_instance("wake_up")
				TaskManager.create_task_instance("go_to_lobby")
				TaskManager.create_task_instance("go_to_cafe")
			Global.DAYS.TUESDAY:
				game_time = Vector2(30, 7)
				player.global_position = morning_start.global_position
				player.STATE_MACHINE.on_child_transition("OperatingPlayerState", {"operable" : foldout, "enter_duration" : 0.01, "exit_duration" : 5})
				player.balance += 50
				TaskManager.create_task_instance("wake_up")
				TaskManager.create_task_instance("go_to_lobby")
				TaskManager.create_task_instance("go_to_cafe")
			Global.DAYS.WEDNESDAY:
				game_time = Vector2(30, 7)
				player.global_position = morning_start.global_position
				player.STATE_MACHINE.on_child_transition("OperatingPlayerState", {"operable" : foldout, "enter_duration" : 0.01, "exit_duration" : 5})
				player.balance += 50
				TaskManager.create_task_instance("wake_up")
				TaskManager.create_task_instance("go_to_lobby")
				TaskManager.create_task_instance("go_to_cafe")
			Global.DAYS.THURSDAY:
				game_time = Vector2(30, 7)
				player.global_position = morning_start.global_position
				player.STATE_MACHINE.on_child_transition("OperatingPlayerState", {"operable" : foldout, "enter_duration" : 0.01, "exit_duration" : 5})
				player.balance += 50
				TaskManager.create_task_instance("wake_up")
				TaskManager.create_task_instance("go_to_lobby")
				TaskManager.create_task_instance("go_to_cafe")
			Global.DAYS.FRIDAY:
				game_time = Vector2(30, 7)
				player.global_position = morning_start.global_position
				player.STATE_MACHINE.on_child_transition("OperatingPlayerState", {"operable" : foldout, "enter_duration" : 0.01, "exit_duration" : 5})
				player.balance += 50
				TaskManager.create_task_instance("wake_up")
				TaskManager.create_task_instance("go_to_lobby")
				TaskManager.create_task_instance("go_to_cafe")
	else:
			game_time = Vector2(0, 21)
			player.global_position = night_start.global_position
			player.rotation = night_start.rotation
			player._player_rotation = night_start.rotation
			TaskManager.create_task_instance("go_to_bed")
	await get_tree().create_timer(0.4).timeout
	player.NOTIFICATION.task_notify()
	if player in your_floor_area.get_overlapping_bodies():
		elevator.initialize(33)
	else:
		elevator.initialize(1)
	
func _process(delta: float) -> void:
	super._process(delta)
	if player.global_position.z > 200:
		player.add_anxiety(0.4)
		player.global_position.z -= 45
	var building_fade_min_distance : float = 200
	var building_fade_max_distance : float = 75
	buildings.global_position = player.global_position
	if Global.night and player.operable == foldout and player.anxiety < 0.02:
		Global.day = (Global.day + 1) as Global.DAYS
		Global.night = false
		Global.change_to_scene("res://levels/apartment/apartment.tscn", true)
	if player in your_floor_area.get_overlapping_bodies():
		building.global_position.z = 4.0
		ground_floor.hide()
		your_floor.show()
		ground_floor_left_hallway.hide()
		ground_floor_right_hallway.hide()
		building_fade_min_distance = 70
		building_fade_max_distance = 0
		buildings.hide()
		world_environment.environment.fog_height_density = 0
		if player in apartment_area.get_overlapping_bodies():
			left_hallway.hide()
			right_hallway.hide()
		else:
			left_hallway.show()
			right_hallway.show()
	elif player in ground_floor_area.get_overlapping_bodies():
		building.global_position.z = -25.576
		ground_floor.show()
		your_floor.hide()
		ground_floor_left_hallway.show()
		ground_floor_right_hallway.show()
		buildings.show()
		world_environment.environment.fog_height_density = -0.03
		TaskManager.complete_task("go_to_lobby")
	else:
		building.global_position.z = -25.576
		ground_floor.show()
		your_floor.hide()
		ground_floor_left_hallway.hide()
		ground_floor_right_hallway.hide()
		buildings.show()
		world_environment.environment.fog_height_density = -0.03
	building.material_override.distance_fade_min_distance = building_fade_min_distance
	building.material_override.distance_fade_max_distance = building_fade_max_distance
	building_inside.material_override.distance_fade_min_distance = building_fade_min_distance
	building_inside.material_override.distance_fade_max_distance = building_fade_max_distance
