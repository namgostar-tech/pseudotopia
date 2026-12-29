## Interactive physical door that opens, closes, locks, and dynamically bleeds light.
class_name Door
extends Interactable

@onready var area_3d: Area3D = $Area3D
@onready var collision: CollisionShape3D = $CollisionShape3D
@onready var door_close: AudioStreamPlayer3D = $DoorClose
@onready var door_open: AudioStreamPlayer3D = $DoorOpen
@onready var door_locked: AudioStreamPlayer3D = get_node_or_null("DoorLocked")

## If true, door swings away from the player when interacted with.
@export var opens_away: bool = true

## If true, door cannot be opened and plays locked sound when clicked.
@export var locked: bool = false

## Swaps swing direction polarity if needed.
@export var opens_opposite: bool = true

## Optional light source that spills through the door opening.
@export var light_spilling_in: Light3D

## Reference to fluorescent fixture providing spill light color/energy.
@export var from_light: FlourescentLight

## Mesh instance associated with the door geometry.
@export var mesh_instance: MeshInstance3D

## Current open/closed state.
var open: bool = false

var start_rot: float = 0.0
var target_rot: float = 0.0

func _ready() -> void:
	super._ready()
	start_rot = rotation_degrees.y
	target_rot = start_rot

func interact() -> void:
	super.interact()
	if not locked:
		toggle_door()
	else:
		if door_locked:
			door_locked.play()

func _physics_process(delta: float) -> void:
	rotation_degrees.y = lerpf(rotation_degrees.y, target_rot, delta * 10.0)
	if collision:
		collision.disabled = abs(rotation_degrees.y - target_rot) > 2.0

func _process(_delta: float) -> void:
	if light_spilling_in and from_light and from_light.omni_light_3d and mesh_instance:
		mesh_instance.layers = 0xfffff
		var distance_to_target: float = remap(abs(target_rot - rotation_degrees.y), 90.0, 0.0, 0.0, 1.0)
		if not open:
			distance_to_target = 1.0 - distance_to_target
		light_spilling_in.light_energy = from_light.omni_light_3d.light_energy * 0.2 * distance_to_target
		light_spilling_in.light_color = from_light.omni_light_3d.light_color

## Toggles door between open and closed target angles.
func toggle_door() -> void:
	if open:
		target_rot = start_rot
		open = false
		if door_close:
			door_close.play()
	else:
		var p_pos := Vector3.ZERO
		if Global.level and is_instance_valid(Global.level) and Global.level.player:
			p_pos = Global.level.player.global_position
		var facing: bool = global_basis.x.dot(p_pos - global_position) >= 0.0
		if facing and opens_away:
			target_rot = start_rot + (90.0 * (-1.0 + (2.0 * float(opens_opposite))))
		else:
			target_rot = start_rot - (90.0 * (-1.0 + (2.0 * float(opens_opposite))))
		open = true
		if door_open:
			door_open.play()

