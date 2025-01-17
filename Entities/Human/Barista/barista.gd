class_name Barista
extends Entity

@export var work_station : Node3D
@export var idle_station : Node3D
@export var coffee_cup_mesh : Node3D
@export var coffee_item : Item

enum STATE {WAITING, WORKING, DONE}

var state = STATE.WAITING

func interact():
	if state == STATE.WAITING:
		Dialogic.start("baristatakeorder")
	elif state == STATE.DONE:
		Dialogic.start("baristagiveorder")

func _on_dialogue(arg : String):
	if arg == "bought_coffee":
		state = STATE.WORKING
	if arg == "take_coffee":
		state = STATE.WAITING
		PLAYER.INVENTORY_INTERFACE.give(coffee_item, 1)
		TaskManager.complete_task("buy_coffee")

func _process(delta: float) -> void:
	match state:
		STATE.WAITING:
			coffee_cup_mesh.hide()
			holding_out_hand = false
			can_interact = true
		STATE.WORKING:
			coffee_cup_mesh.hide()
			holding_out_hand = false
			can_interact = false
		STATE.DONE:
			coffee_cup_mesh.show()
			holding_out_hand = true
			can_interact = true
