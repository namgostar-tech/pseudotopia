class_name Interactable
extends RigidBody3D

@export var COLLISION_SHAPE_3D : CollisionShape3D
@export var can_interact : bool = true

var PLAYER : Player

signal interacted

func _ready():
	PLAYER = get_tree().current_scene.player

func interact():
	interacted.emit()
