class_name StackedDrops
extends Interactable

@onready var meshes: Node3D = $Meshes

@export var item : Item
@export var number_in_stack : int = 1
@export var max_stack_size : int = 12
@export var can_pull_from_stack : bool = false

var full : bool

signal stack_updated

func _ready() -> void:
	super._ready()
	update_visible_meshes()

func interact() -> void:
	super.interact()
	if PLAYER.HAND.get_child_count() > 0 \
	and PLAYER.HAND.get_child(0) is Drop \
	and PLAYER.HAND.get_child(0).item == item:
		var new_stack_size = number_in_stack + PLAYER.HAND.get_child(0).quantity
		if new_stack_size <= max_stack_size:
			number_in_stack += PLAYER.HAND.get_child(0).quantity
			PLAYER.HAND.get_child(0).queue_free()
		else:
			var player_will_keep = new_stack_size - max_stack_size
			number_in_stack = max_stack_size
			PLAYER.HAND.get_child(0).quantity = player_will_keep
		update_visible_meshes()
	elif number_in_stack > 1 and can_pull_from_stack:
		var new_drop = Drop.new()
		new_drop.item = item
		PLAYER.INVENTORY_INTERFACE.pick_up(new_drop)
		number_in_stack -= 1
		update_visible_meshes()

func update_visible_meshes() -> void:
	PLAYER.pick_up_sound.play()
	for mesh in meshes.get_children():
		if mesh.get_index() < number_in_stack:
			mesh.show()
		else:
			mesh.hide()
	full = number_in_stack == max_stack_size
	stack_updated.emit()
