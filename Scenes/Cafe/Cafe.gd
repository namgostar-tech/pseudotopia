class_name Cafe
extends GameScene

@onready var boarded: MeshInstance3D = $NavigationRegion3D/Inside/Boarded
@onready var buildings: Node3D = $Buildings
@onready var audio_stream_player: AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var blue_chair: MeshInstance3D = $BlueChair
@onready var homeless_hoffman: Node3D = $NavigationRegion3D/Inside/Chairs/Chair14/HomelessHoffman
@onready var vanagon: StaticBody3D = $Vanagon
@onready var wooden_door: Door = $NavigationRegion3D/Inside/Doors/WoodenDoor
@onready var wooden_door_2: Door = $NavigationRegion3D/Inside/Doors/WoodenDoor2
@onready var lamp: Lamp = $NavigationRegion3D/Inside/Lamp
@onready var lamp_2: Lamp = $NavigationRegion3D/Inside/Lamp2
@onready var lamp_3: Lamp = $NavigationRegion3D/Inside/Lamp3
@onready var barista: Barista = $NavigationRegion3D/Barista
@onready var fire: Node3D = $NavigationRegion3D/Inside/Fire
@onready var candle: Node3D = $NavigationRegion3D/Inside/Candle
@onready var omni_light_3d: OmniLight3D = $NavigationRegion3D/Inside/Fireplace/OmniLight3D

func _ready() -> void:
	super._ready()
	if !Global.night:
		lamp.turn_on()
		lamp_2.turn_on()
		lamp_3.turn_on()
		match Global.day:
			Global.DAYS.MONDAY:
				game_time = Vector2(50, 7)
				world_environment.environment.background_energy_multiplier = 1.2
				TaskManager.create_task_instance("buy_coffee")
				TaskManager.create_task_instance("drink_coffee")
				TaskManager.create_task_instance("go_to_work")
				homeless_hoffman.queue_free()
			Global.DAYS.TUESDAY:
				game_time = Vector2(50, 7)
				world_environment.environment.background_energy_multiplier = 1.2
				TaskManager.create_task_instance("buy_coffee")
				TaskManager.create_task_instance("drink_coffee")
				TaskManager.create_task_instance("go_to_work")
				homeless_hoffman.queue_free()
			Global.DAYS.WEDNESDAY:
				game_time = Vector2(50, 7)
				world_environment.environment.background_energy_multiplier = 1.2
				TaskManager.create_task_instance("buy_coffee")
				TaskManager.create_task_instance("drink_coffee")
				TaskManager.create_task_instance("go_to_work")
				homeless_hoffman.queue_free()
			Global.DAYS.THURSDAY:
				game_time = Vector2(50, 7)
				world_environment.environment.background_energy_multiplier = 1.2
				TaskManager.create_task_instance("buy_coffee")
				TaskManager.create_task_instance("drink_coffee")
				TaskManager.create_task_instance("go_to_work")
				homeless_hoffman.queue_free()
			Global.DAYS.FRIDAY:
				game_time = Vector2(50, 7)
				world_environment.environment.background_energy_multiplier = 1.2
				TaskManager.create_task_instance("go_to_work")
				homeless_hoffman.queue_free()
				blue_chair.queue_free()
				vanagon.queue_free()
				barista.queue_free()
				wooden_door.locked = true
				wooden_door_2.locked = true
				boarded.show()
				lamp.turn_off()
				lamp_2.turn_off()
				lamp_3.turn_off()
				fire.queue_free()
				candle.queue_free()
				omni_light_3d.hide()
	else:
		lamp.turn_off()
		lamp_2.turn_on()
		lamp_3.turn_off()
		match Global.day:
			Global.DAYS.MONDAY:
				game_time = Vector2(8, 18)
				world_environment.environment.background_energy_multiplier = 0.3
				TaskManager.create_task_instance("find_logan")
				blue_chair.queue_free()
			Global.DAYS.TUESDAY:
				game_time = Vector2(8, 18)
				world_environment.environment.background_energy_multiplier = 0.3
				TaskManager.create_task_instance("find_logan")
				blue_chair.queue_free()
			Global.DAYS.WEDNESDAY:
				game_time = Vector2(8, 18)
				world_environment.environment.background_energy_multiplier = 0.3
				TaskManager.create_task_instance("find_logan")
				blue_chair.queue_free()
			Global.DAYS.THURSDAY:
				game_time = Vector2(8, 18)
				world_environment.environment.background_energy_multiplier = 0.3
				TaskManager.create_task_instance("find_logan")
				blue_chair.queue_free()
			Global.DAYS.FRIDAY:
				game_time = Vector2(8, 18)
				world_environment.environment.background_energy_multiplier = 0.3
				TaskManager.create_task_instance("find_logan")
				blue_chair.queue_free()
	await get_tree().create_timer(0.4).timeout
	player.NOTIFICATION.task_notify()

func _process(delta: float) -> void:
	super._process(delta)
	buildings.global_position = player.global_position

func _on_wooden_door_interacted() -> void:
	if !audio_stream_player.playing:
		audio_stream_player.play()
		print(audio_stream_player.playing)
