class_name ItemContainer
extends PanelContainer

var inventory: Inventory
@onready var label = $Label
@onready var item_holder = $ItemViewer/SubViewport/ItemHolder

@export var slot : Slot

func _ready() -> void:
	mouse_entered.connect(select)
	mouse_exited.connect(deselect)
	focus_entered.connect(select)
	focus_exited.connect(deselect)
	put_slot(slot)

func _process(delta) -> void:
	if inventory.INVENTORY_INTERFACE.prev_selection == self:
		modulate = Color(1.0, 1.0, 1.0, 0.8)
	else:
		modulate = Color(1.0, 1.0, 1.0, 1.0)
	if slot and slot.quantity > 1 and slot.quantity != int(label.text):
		label.text = str(slot.quantity)
		label.show()
	elif !slot or (slot and slot.quantity == 1):
		label.hide()
	else:
		label.show()

func select() -> void:
	grab_focus()
	inventory.INVENTORY_INTERFACE.selection = self

func deselect() -> void:
	inventory.INVENTORY_INTERFACE.selection = null

func put_slot(new_slot : Slot) -> bool:
	var succeed : bool
	if new_slot and slot and new_slot != slot and new_slot.item == slot.item and slot.item.stackable:
		slot.quantity += new_slot.quantity
		succeed = true
	elif new_slot and slot and ((new_slot == slot or slot.item != new_slot.item) or !slot.item.stackable):
		succeed = false
	elif new_slot and slot == null:
		slot = new_slot
		if slot and slot.item:
			if item_holder.get_child_count() > 0:
				item_holder.get_child(0).queue_free()
			var drop : Drop = slot.item.drop.instantiate()
			drop.item = new_slot.item
			item_holder.add_child(drop)
			drop.freeze = true
			succeed = true
	else:
		slot = null
		if item_holder.get_child_count() > 0:
			item_holder.get_child(0).queue_free()
		succeed = false
	return succeed
