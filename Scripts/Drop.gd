class_name Drop
extends Interactable

@export var item : Item
@export var quantity : int = 1
@export var mesh : MeshInstance3D

func interact():
	super.interact()
	PLAYER.INVENTORY_INTERFACE.pick_up(self)
