extends Node3D

@onready var sprite_3d: Sprite3D = $Sprite3D
@onready var timer: Timer = $Timer
@onready var sprite_3d_2: Sprite3D = $Sprite3D2

@export var ad_array : Array[Texture2D]
@export var creepy_ad_array : Array[Texture2D]

func _ready() -> void:
	timer.timeout.connect(new_random_ad)
	new_random_ad()

func _physics_process(delta) -> void:
	if Global.level and Global.level.player and Global.level.player.anxiety > 0.6:
		if randf() < remap(Global.level.player.anxiety, 0.6, 1.0, 0.0, 1.0):
			sprite_3d_2.show()
		else:
			sprite_3d_2.hide()
	else:
		sprite_3d_2.hide()

func new_random_ad() -> void:
	sprite_3d.texture = ad_array.pick_random()
	sprite_3d_2.texture = creepy_ad_array.pick_random()
	timer.wait_time = randf_range(3.0, 6.0)
	timer.start()
