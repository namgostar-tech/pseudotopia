class_name Drop
extends Interactable

var in_hand = false

@export var item : Item
@export var quantity : int = 1
@export var mesh : MeshInstance3D
@export var quantity_label : Label3D
@export var shadow : Decal

@export var current_floor : int = 0

var previous_visibility : bool
var previous_freeze : bool
var collision_shape_prev_disabled : bool
var shadow_offset : Vector3

var previous_applied : bool = false

func _ready() -> void:
	super._ready()
	if get_tree().root == get_parent() or get_tree().current_scene.player.HAND == get_parent():
		add_to_group("Drops")
	update_quantity_label()
	previous_visibility = visible
	previous_freeze = freeze
	collision_shape_prev_disabled = COLLISION_SHAPE_3D.disabled
	if shadow:
		shadow_offset = shadow.position
	if current_scene is DataCenter and current_scene.server_room.player_on_floor:
		current_floor = current_scene.server_room.current_floor
	
func interact():
	super.interact()
	PLAYER.INVENTORY_INTERFACE.pick_up(self)

func update_quantity_label():
	if get_parent() == PLAYER.HAND:
		quantity_label.hide()
	else:
		if quantity_label:
			quantity_label.text = str(quantity)
			if quantity < 2:
				quantity_label.hide()
			else:
				quantity_label.show()

func _process(delta):
	if shadow:
		shadow.global_position = global_position + shadow_offset
	if current_scene and current_scene is DataCenter and get_parent() is not ItemHolder and get_parent() is not Hand:
		if current_scene.server_room.current_floor == current_floor or current_floor == 0:
			if not previous_applied:
				visible = previous_visibility
				freeze = previous_freeze
				COLLISION_SHAPE_3D.disabled = collision_shape_prev_disabled
				previous_applied = true
				# print("Hi! I'm " + name + ". Should I be visible?: " + str(visible) + " Because I sure was visible earlier!: " + str(previous_visibility))
		else:
			if previous_applied:
				previous_visibility = visible
				previous_freeze = freeze
				collision_shape_prev_disabled = COLLISION_SHAPE_3D.disabled
				previous_applied = false
			visible = false
			freeze = true
			COLLISION_SHAPE_3D.disabled = true
