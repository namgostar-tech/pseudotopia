class_name Interactable
extends RigidBody3D

@export var COLLISION_SHAPE_3D : CollisionShape3D

var PLAYER : Player

var can_interact : bool = true

func _ready():
	PLAYER = get_tree().current_scene.player
	print(get_tree().current_scene)

func interact():
	# print("Interacted with " + name)
	pass
