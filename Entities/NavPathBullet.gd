class_name NavPathBullet
extends Area3D

@export var radius : float = 0.25

var current_step : int = 0
var last_step : int = 0
var testing_colliders : Array = []
var current_colliders : Array = []

func _init() -> void:
	name = "NavPathBullet"

func _ready() -> void:
	var bullet_collision = CollisionShape3D.new()
	var bullet_shape = SphereShape3D.new()
	var bullet_view = CSGSphere3D.new()
	bullet_view.radius = radius
	bullet_shape.radius = radius
	bullet_collision.shape = bullet_shape
	add_child(bullet_collision)
	add_child(bullet_view)

func increment_step(nav_path_array : PackedVector3Array, delta : float):
	last_step = nav_path_array.size() - 1
	update_colliders(nav_path_array)
	if current_step < last_step:
		if global_position.distance_to(nav_path_array[current_step]) < radius / 2.0:
			current_step += 1
	elif current_step == last_step:
		if global_position.distance_to(nav_path_array[last_step]) < radius / 2.0:
			current_step = 0
			global_position = nav_path_array[0]
	else:
		current_step = 0
		global_position = nav_path_array[0]
	global_position = global_position.move_toward(nav_path_array[current_step], 0.1)

func update_colliders(nav_path_array : PackedVector3Array):
	for collider in get_overlapping_bodies():
		if collider is Interactable and (testing_colliders.is_empty() or !testing_colliders.has(collider)):
			testing_colliders.append(collider)
	if current_step == last_step and global_position.distance_to(nav_path_array[last_step]) < radius / 2.0:
		# At the end of the path, this will move all the tested colliders
		# into the current_colliders array
		for collider in testing_colliders:
			if current_colliders.is_empty() or !current_colliders.has(collider):
				current_colliders.append(collider)
		# This creates an array containing colliders that are still
		# in current_colliders but no longer in testing_colliders
		var colliders_to_erase : Array = []
		for collider in current_colliders:
			if testing_colliders.is_empty() or !testing_colliders.has(collider):
				colliders_to_erase.append(collider)
		# This erases all colliders_to_erase from current_colliders
		for collider in colliders_to_erase:
			if !current_colliders.is_empty() and current_colliders.has(collider):
				current_colliders.erase(collider)
		testing_colliders = []
