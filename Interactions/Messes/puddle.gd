class_name Puddle
extends Interactable

@onready var sprite_3d: AnimatedSprite3D = $Sprite3D
@onready var collision_shape_3d: CollisionShape3D = $CollisionShape3D

@export var current_floor : int = 0

func _ready() -> void:
	super._ready()
	sprite_3d.play("default")
	current_scene = get_tree().current_scene
	if current_scene is DataCenter and current_scene.server_room.player_on_floor:
		current_floor = current_scene.server_room.current_floor

func interact():
	super.interact()
	if PLAYER.HAND.get_child_count() > 0 and PLAYER.HAND.get_child(0) is Mop:
		queue_free()

func _process(delta):
	if current_scene is DataCenter and get_parent() is not ItemHolder:
		if current_scene.server_room.current_floor == current_floor or current_floor == 0:
			show()
			collision_shape_3d.disabled = false
		else:
			hide()
			collision_shape_3d.disabled = true
