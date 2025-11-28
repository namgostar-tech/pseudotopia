class_name Door
extends Interactable

@onready var area_3d = $Area3D
@onready var collision = $CollisionShape3D
@onready var door_close: AudioStreamPlayer3D = $DoorClose
@onready var door_open: AudioStreamPlayer3D = $DoorOpen
@onready var door_locked: AudioStreamPlayer3D = $DoorLocked

@export var opens_away : bool = true
@export var locked : bool = false
@export var opens_opposite : bool = true

@export var light_spilling_in : Light3D
@export var from_light : FlourescentLight
@export var mesh_instance : MeshInstance3D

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
	else:
		door_locked.play()

func _physics_process(delta):
	rotation_degrees.y = lerpf(rotation_degrees.y, target_rot, delta * 10)
	collision.disabled = abs(rotation_degrees.y - target_rot) > 2

func _process(delta: float) -> void:
	if light_spilling_in:
		mesh_instance.layers = 0xfffff
		var distance_to_target = remap(abs(target_rot - rotation_degrees.y), 90, 0, 0, 1)
		if !open:
			distance_to_target = 1 - distance_to_target
		light_spilling_in.light_energy = from_light.omni_light_3d.light_energy * 0.2 * distance_to_target
		light_spilling_in.light_color = from_light.omni_light_3d.light_color
	
func toggle_door():
	if open:
		target_rot = start_rot
		open = false
		door_close.play()
	else:
		var facing = global_basis.x.dot(get_tree().current_scene.player.global_position - global_position) >= 0
		if facing and opens_away:
			target_rot = start_rot + (90 * (-1 + (2 * int(opens_opposite))))
		else:
			target_rot = start_rot - (90 * (-1 + (2 * int(opens_opposite))))
		open = true
		door_open.play()
