class_name Inventory
extends GridContainer

@export var INVENTORY_INTERFACE : InventoryInterface
@export var ITEM_CONTAINER_COUNT : int = 10
@export var ITEM_CONTAINER : ItemContainer
@export var slot_array : Array
@export var item_array :  Array[Item]

var item_containers : Array[ItemContainer]

func _ready() -> void:
	#await get_tree().create_timer(0.02).timeout
	ITEM_CONTAINER.inventory = self
	item_containers.append(ITEM_CONTAINER)
	var template_viewer := ITEM_CONTAINER.get_node_or_null("ItemViewer") as SubViewportContainer
	var restore_stretch := false
	if template_viewer and template_viewer.stretch:
		template_viewer.stretch = false
		restore_stretch = true
	for container in ITEM_CONTAINER_COUNT - 1:
		var new_container = ITEM_CONTAINER.duplicate()
		new_container.name = "ItemContainer" + str(container + 2)
		if restore_stretch:
			var new_viewer := new_container.get_node_or_null("ItemViewer") as SubViewportContainer
			if new_viewer:
				new_viewer.stretch = true
		new_container.inventory = self
		add_child(new_container)
		item_containers.append(new_container)
	if restore_stretch:
		template_viewer.stretch = true
	load_inv_array()
	#for i in ITEM_CONTAINER_COUNT:
		#if slot_array[i]:
			#item_containers[i].put_slot(slot_array[i])

func clear_inv() -> void:
	slot_array.clear()
	for item_container in item_containers:
		item_container.slot = null
		if item_container.item_holder.get_child_count() > 0:
			item_container.item_holder.get_child(0).queue_free()

func save_inv_array() -> Array:
	var save_array : Array = []
	for i in ITEM_CONTAINER_COUNT:
		if item_containers[i].slot:
			if item_containers[i].slot.item.custom_data:
				save_array.append({
					"item" : item_containers[i].slot.item.title,
					"item_custom_data" : item_containers[i].slot.item.custom_data,
					"quantity" : item_containers[i].slot.quantity
				})
			else:
				save_array.append({
					"item" : item_containers[i].slot.item.title,
					"item_custom_data" : null,
					"quantity" : item_containers[i].slot.quantity
				})
		else:
			save_array.append(null)
	return save_array

func load_inv_array(save_array : Array = []) -> void:
	var new_slot_array : Array = []
	if !save_array.is_empty():
		for i in save_array:
			if i and i["quantity"] > 0:
				var new_slot : Slot = Slot.new()
				var new_item : Item
				for item in item_array:
					if item.title == i["item"]:
						new_item = item
				new_slot.item = new_item
				if new_slot.item and new_slot.item.custom_data:
					new_slot.item = new_item.duplicate(true)
					new_slot.item.custom_data = i["item_custom_data"]
				new_slot.quantity = i["quantity"]
				new_slot_array.append(new_slot)
			else:
				new_slot_array.append(null)
		slot_array = new_slot_array
	for i in ITEM_CONTAINER_COUNT:
		item_containers[i].put_slot(null)
	for i in ITEM_CONTAINER_COUNT:
		if slot_array[i]:
			item_containers[i].put_slot(slot_array[i])
	
