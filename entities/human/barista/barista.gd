class_name Barista
extends Entity

@export var work_station : Node3D
@export var idle_station : Node3D
@export var coffee_cup_mesh : Node3D
@export var coffee_item : Item

enum STATE {WAITING, WORKING, DONE}

var state = STATE.WAITING

func interact() -> void:
	if Global.night:
		match Global.day:
			Global.DAYS.MONDAY:
				Dialogic.start("barista_monday")
			Global.DAYS.TUESDAY:
				Dialogic.start("barista_tuesday")
			Global.DAYS.WEDNESDAY:
				Dialogic.start("barista_wednesday")
			Global.DAYS.THURSDAY:
				Dialogic.start("barista_thursday")
	else:
		if state == STATE.WAITING:
			Dialogic.start("baristatakeorder")
		elif state == STATE.DONE:
			Dialogic.start("baristagiveorder")

func _on_dialogue(arg : String) -> void:
	if arg == "bought_coffee":
		state = STATE.WORKING
	if arg == "take_coffee":
		state = STATE.WAITING
		if PLAYER.INVENTORY_INTERFACE.is_inventory_full():
			PLAYER.INVENTORY_INTERFACE.drop_first_or_second_if_first_is_phone()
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
