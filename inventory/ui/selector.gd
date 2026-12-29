class_name Selector
extends PanelContainer

@export var label: Label
@export var item_viewer: SubViewportContainer
@export var inventory_interface: InventoryInterface
@onready var item_holder = $ItemViewer/SubViewport/ItemHolder

var selection : ItemContainer
var slot : Slot

func _ready() -> void:
	hide()
	global_position = Vector2.ONE * -(size)

func _process(delta) -> void:
	item_viewer.global_position = get_global_mouse_position() - Vector2(((item_viewer.size.x * inventory_interface.scale.x) / 2), ((item_viewer.size.y * inventory_interface.scale.y) / 2))

func select(new_selection) -> void:
	selection = new_selection
	if selection:
		show()
		global_position = selection.global_position
	else:
		global_position = Vector2.ONE * -(size)

func put_slot(new_slot : Slot) -> bool:
	var succeed : bool
	if new_slot and slot and new_slot != slot and new_slot.item == slot.item:
		slot.quantity += new_slot.quantity
		succeed = true
	elif new_slot and slot and (new_slot == slot or slot.item != new_slot.item):
		succeed = false
	elif new_slot and slot == null:
		slot = new_slot
		if slot:
			if item_holder.get_child_count() > 0:
				item_holder.get_child(0).queue_free()
			var drop : Drop = slot.item.drop.instantiate()
			drop.freeze = true
			item_holder.add_child(drop)
			succeed = true
	else:
		slot = null
		if item_holder.get_child_count() > 0:
			item_holder.get_child(0).queue_free()
		succeed = false
	return succeed
