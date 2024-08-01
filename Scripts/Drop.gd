class_name Drop
extends Interactable

@export var item : Item
@export var quantity : int = 1
@export var mesh : MeshInstance3D

func _ready() -> void:
	super._ready()
	if get_tree().root == get_parent() or get_tree().current_scene.player.HAND == get_parent():
		add_to_group("Drops")
	
func interact():
	super.interact()
	PLAYER.INVENTORY_INTERFACE.pick_up(self)
