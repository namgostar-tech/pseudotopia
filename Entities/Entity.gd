class_name Entity
extends CharacterBody3D

@export var health : float = 10.0
@export var COLLISION_SHAPE_3D : CollisionShape3D

var PLAYER : Player

var can_interact : bool = true

func _ready():
	PLAYER = get_tree().current_scene.player

func interact():
	# print("Interacted with " + name)
	pass
