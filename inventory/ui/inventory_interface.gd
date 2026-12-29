class_name InventoryInterface
extends Control

@export var PRIMARY_INVENTORY : Inventory
@export var SELECTOR : Selector
@export var PREV_SELECTOR : Selector
@onready var point_at: Node2D = $PointAt

var selection : ItemContainer
var prev_selection : ItemContainer

var mouse_input : bool = true

func _process(delta) -> void:
	if SELECTOR.selection != selection:
		SELECTOR.select(selection)

func _input(event) -> void:
	if visible:
		if event.is_action_pressed("ui_accept"):
			if !PREV_SELECTOR.selection:
				if selection and selection.slot:
					PREV_SELECTOR.select(selection)
					prev_selection = selection
					SELECTOR.put_slot(selection.slot)
			else:
				if selection and selection.put_slot(SELECTOR.slot):
					prev_selection.put_slot(null)
					PREV_SELECTOR.select(null)
					prev_selection = null
					SELECTOR.put_slot(null)
				elif selection and !selection.put_slot(SELECTOR.slot):
					PREV_SELECTOR.select(null)
					prev_selection = null
					SELECTOR.put_slot(null)
				else:
					drop(prev_selection)
					PREV_SELECTOR.select(null)
					prev_selection = null
					SELECTOR.put_slot(null)
		elif event.is_action_pressed("ui_place_one"):
			if PREV_SELECTOR.selection:
				if SELECTOR.slot.quantity > 1:
					var put_one_slot = SELECTOR.slot.duplicate()
					put_one_slot.quantity = 1
					if selection and selection.put_slot(put_one_slot):
						SELECTOR.slot.quantity -= 1
					else:
						drop(prev_selection, true)
				elif selection and selection.put_slot(SELECTOR.slot):
					prev_selection.put_slot(null)
					PREV_SELECTOR.select(null)
					prev_selection = null
					SELECTOR.put_slot(null)
				elif selection and !selection.put_slot(SELECTOR.slot):
					PREV_SELECTOR.select(null)
					prev_selection = null
					SELECTOR.put_slot(null)
				else:
					drop(prev_selection)
					PREV_SELECTOR.select(null)
					prev_selection = null
					SELECTOR.put_slot(null)
			elif selection and selection.slot:
				drop(selection, false, true)
				selection.put_slot(null)
				if Global.level and Global.level.player:
					var state_machine := Global.level.player.STATE_MACHINE
					var operable = state_machine.CURRENT_STATE.operable
					if operable:
						state_machine.on_child_transition("OperatingPlayerState", {"operable" : operable, "enter_duration" : 0.0})
					else:
						state_machine.on_child_transition("IdlePlayerState", {"menu" : self})
		elif event.is_action_pressed("ui_drop"):
			if !PREV_SELECTOR.selection and selection and selection.slot:
				drop(selection)
				selection.put_slot(null)
			elif PREV_SELECTOR.selection:
				drop(prev_selection)
				prev_selection.put_slot(null)
				PREV_SELECTOR.select(null)
				prev_selection = null
				SELECTOR.put_slot(null)
		elif event.is_action_pressed("ui_drop_one"):
			if !PREV_SELECTOR.selection and selection and selection.slot:
				if selection.slot.quantity > 1:
					drop(selection, true)
				else:
					drop(selection)
			elif PREV_SELECTOR.selection:
				if PREV_SELECTOR.selection.slot.quantity > 1:
					drop(prev_selection, true)
				else:
					drop(prev_selection)
					prev_selection.put_slot(null)
					PREV_SELECTOR.select(null)
					prev_selection = null
					SELECTOR.put_slot(null)
				
func enable() -> void:
	show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	PRIMARY_INVENTORY.item_containers[0].grab_focus()

func disable() -> void:
	hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func drop(container : ItemContainer, drop_one : bool = false, holding : bool = false) -> void:
	var new_drop_duplicate = container.slot.item.drop.duplicate()
	var new_drop : Drop = new_drop_duplicate.instantiate()
	new_drop.item = container.slot.item
	new_drop.quantity = container.slot.quantity
	if drop_one:
		container.slot.quantity -= 1
		new_drop.quantity = 1
	else:
		container.put_slot(null)
	if holding:
		var new_material = new_drop.mesh.material_override.duplicate()
		new_material.set_shader_parameter("in_hand", true)
		new_drop.mesh.material_override = new_material
		new_drop.mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if new_drop is Phone:
			var new_screen_material = new_drop.screen_mesh.material_override.duplicate()
			new_screen_material.set_flag(0, true)
			new_drop.screen_mesh.material_override = new_screen_material
		new_drop.freeze = true
		new_drop.COLLISION_SHAPE_3D.disabled = true
		new_drop.position = new_drop.item.custom_position - Vector3(0, 0.05, 0)
		new_drop.rotation_degrees = new_drop.item.custom_rotation_degrees - Vector3(5, 10, 5)
		if Global.level and Global.level.player:
			Global.level.player.HAND.add_child(new_drop)
	else:
		var new_material = new_drop.mesh.material_override.duplicate()
		new_material.set_shader_parameter("in_hand", false)
		new_drop.mesh.material_override = new_material
		new_drop.mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if new_drop is Phone:
			var new_screen_material = new_drop.screen_mesh.material_override.duplicate()
			new_screen_material.set_flag(0, false)
			new_drop.screen_mesh.material_override = new_screen_material
		new_drop.rotation_degrees.x = randf_range(-10, 10)
		new_drop.rotation_degrees.y = randf_range(-10, 10)
		new_drop.rotation_degrees.z = randf_range(-10, 10)
		get_tree().get_root().add_child(new_drop)
		if Global.level and Global.level.player:
			var cam := Global.level.player.CAMERA_CONTROLLER
			new_drop.global_position = (cam.global_transform.basis * (Vector3.FORWARD * 0.75)) + cam.global_position

func pick_up(new_drop : Drop) -> void:
	var new_slot = Slot.new()
	new_slot.item = new_drop.item
	new_slot.quantity = new_drop.quantity
	var same_item_container : ItemContainer
	for container in PRIMARY_INVENTORY.item_containers:
		if container.slot and container.slot.item == new_slot.item:
			same_item_container = container
			break
	if same_item_container and same_item_container.slot.item.stackable:
		same_item_container.slot.quantity += new_slot.quantity
		new_drop.queue_free()
	else:
		for container in PRIMARY_INVENTORY.item_containers:
			if !container.slot:
				container.put_slot(new_slot)
				new_drop.queue_free()
				break

func give(item : Item, quantity : int) -> void:
	var new_slot = Slot.new()
	new_slot.item = item
	new_slot.quantity = quantity
	var same_item_container : ItemContainer
	for container in PRIMARY_INVENTORY.item_containers:
		if container.slot and container.slot.item == new_slot.item:
			same_item_container = container
			break
	if same_item_container and same_item_container.slot.item.stackable:
		same_item_container.slot.quantity += new_slot.quantity
	else:
		for container in PRIMARY_INVENTORY.item_containers:
			if !container.slot:
				container.put_slot(new_slot)
				break

func is_inventory_full() -> bool:
	for container in PRIMARY_INVENTORY.item_containers:
		if !container.slot:
			return false
	return true

func drop_first_or_second_if_first_is_phone() -> bool:
	if PRIMARY_INVENTORY.item_containers.size() == 0:
		return false

	var first_container : ItemContainer = PRIMARY_INVENTORY.item_containers[0]

	# If first slot exists and is NOT a Phone -> drop it
	if first_container.slot and first_container.slot.item and !(first_container.slot.item.title == "Phone"):
		drop(first_container)
		first_container.put_slot(null)
		return true

	# If first is a Phone, try to drop the second slot (if it exists and has a slot)
	if first_container.slot and (first_container.slot.item.title == "Phone"):
		if PRIMARY_INVENTORY.item_containers.size() > 1:
			var second_container : ItemContainer = PRIMARY_INVENTORY.item_containers[1]
			if second_container.slot:
				drop(second_container)
				second_container.put_slot(null)
				return true

	return false

func has_floppy_disk() -> bool:
	for container in PRIMARY_INVENTORY.item_containers:
		if container.slot and container.slot.item and container.slot.item.title == "Floppy Disk":
			return true
	return false
