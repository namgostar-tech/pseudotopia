extends Node3D

var grass = []
var current_grass
var timer : Timer

var first_frame = true

@export var grass_cull_distance : int = 20

func _ready():
	for i in self.get_children():
		grass.append(i)
	timer = Timer.new()
	timer.wait_time = 0.1
	timer.one_shot = false
	timer.timeout.connect(_on_Grass_update_timer_timeout)
	add_child(timer)
	timer.start()

func _on_Grass_update_timer_timeout():
	for a in grass:
		var distance_to_grass = Global.player.global_transform.origin.distance_to(a.global_transform.origin)
		if distance_to_grass > grass_cull_distance:
			a.visible = false
		else:
			a.visible =  true
