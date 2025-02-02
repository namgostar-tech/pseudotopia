class_name Door
extends Interactable

@onready var area_3d = $Area3D
@onready var collision = $CollisionShape3D

@export var opens_away : bool = true
@export var locked : bool = false
@export var opens_opposite : bool = true

var open : bool = false

var start_rot : float = 0.0
var target_rot : float = 0.0

func _ready():
	start_rot = rotation_degrees.y
	target_rot = start_rot

func interact():
	super.interact()
	if !locked:
		toggle_door()

func _physics_process(delta):
	rotation_degrees.y = lerpf(rotation_degrees.y, target_rot, delta * 10)
	collision.disabled = abs(rotation_degrees.y - target_rot) > 2
	
func toggle_door():
	if open:
		target_rot = start_rot
		open = false
	else:
		var facing = global_basis.x.dot(get_tree().current_scene.player.global_position - global_position) >= 0
		if facing and opens_away:
			target_rot = start_rot + (90 * (-1 + (2 * int(opens_opposite))))
		else:
			target_rot = start_rot - (90 * (-1 + (2 * int(opens_opposite))))
		open = true
