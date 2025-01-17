extends GameScene

@onready var buildings: Node3D = $Buildings

func _ready() -> void:
	super._ready()
	if !Global.night:
		match Global.day:
			Global.DAYS.MONDAY:
				game_time = Vector2(58, 7)
				TaskManager.create_task_instance("clock_in")
	await get_tree().create_timer(0.4).timeout
	player.NOTIFICATION.task_notify()

func _process(delta: float) -> void:
	super._process(delta)
	buildings.global_position = player.global_position
