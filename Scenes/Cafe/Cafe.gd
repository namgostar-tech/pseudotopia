class_name Cafe
extends GameScene

@onready var buildings: Node3D = $Buildings
@onready var audio_stream_player: AudioStreamPlayer3D = $AudioStreamPlayer3D

func _ready() -> void:
	super._ready()
	if !Global.night:
		match Global.day:
			Global.DAYS.MONDAY:
				game_time = Vector2(50, 7)
				world_environment.environment.background_energy_multiplier = 1.2
				TaskManager.create_task_instance("buy_coffee")
				TaskManager.create_task_instance("drink_coffee")
				TaskManager.create_task_instance("go_to_work")
	else:
		match Global.day:
			Global.DAYS.MONDAY:
				game_time = Vector2(8, 18)
				world_environment.environment.background_energy_multiplier = 0.3
				TaskManager.create_task_instance("buy_drink")
	await get_tree().create_timer(0.4).timeout
	player.NOTIFICATION.task_notify()

func _process(delta: float) -> void:
	super._process(delta)
	buildings.global_position = player.global_position

func _on_wooden_door_interacted() -> void:
	if !audio_stream_player.playing:
		audio_stream_player.play()
		print(audio_stream_player.playing)
