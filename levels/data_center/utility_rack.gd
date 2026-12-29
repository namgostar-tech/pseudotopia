class_name UtilityRack
extends Interactable

@onready var mop_instance: Mop = $Mop
@onready var plunger_instance: Plunger = $Plunger

var mop : Mop
var plunger : Plunger

signal item_put

func _ready() -> void:
	super._ready()
	mop = mop_instance.duplicate()
	plunger = plunger_instance.duplicate()

func interact() -> void:
	super.interact()
	var item_in_player_hand = null
	if PLAYER.HAND.get_children().size() > 0:
			item_in_player_hand = PLAYER.HAND.get_child(0)
	if item_in_player_hand and item_in_player_hand is Mop:
		if !has_node("Mop"):
			item_in_player_hand.queue_free()
			add_child(mop.duplicate())
	elif item_in_player_hand and item_in_player_hand is Plunger:
		if !has_node("Plunger"):
			item_in_player_hand.queue_free()
			add_child(plunger.duplicate())
	item_put.emit()
