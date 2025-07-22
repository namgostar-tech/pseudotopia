class_name Interactable
extends RigidBody3D

@export var COLLISION_SHAPE_3D : CollisionShape3D
@export var can_interact : bool = true

var PLAYER : Player
var current_scene : GameScene

signal interacted

func _ready():
	current_scene = get_tree().current_scene
	PLAYER = get_tree().current_scene.player

func interact():
	interacted.emit()
		
