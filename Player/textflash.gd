class_name TextFlash
extends Label

@onready var clip: TextureRect = $clip
@onready var cloud: TextureRect = $clip/cloud
@onready var teleport_timer: Timer = $teleport
@onready var die: Timer = $die
@onready var user_interface: Control = $"../../UserInterface"

var min_bound = 0
var max_bound = 0
var among = 1

func _ready():
	teleport_timer.timeout.connect(teleport)
	die.timeout.connect(queue_free)
	teleport()
	teleport_timer.start()
	die.start()

func teleport():
	position.x = randi_range(min_bound, max_bound)
	modulate.a = randf()
	if among == 1:
		scale.x = randf_range(1.5, 8.0)
	elif among == 2:
		scale.x = randf_range(1.0, 7.0)
	else:
		scale.x = randf_range(0.5, 6.0) 
	scale.y = randf_range(0.7, 6.0)
	if user_interface.window_size:
		position.y = randi_range(0, user_interface.window_size.y)
	teleport_timer.start()
