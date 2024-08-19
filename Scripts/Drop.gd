class_name Drop
extends Interactable

var in_hand = false

@export var item : Item
@export var quantity : int = 1
@export var mesh : MeshInstance3D
@export var quantity_label : Label3D

func _ready() -> void:
	super._ready()
	if get_tree().root == get_parent() or get_tree().current_scene.player.HAND == get_parent():
		add_to_group("Drops")
	update_quantity_label()
	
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
