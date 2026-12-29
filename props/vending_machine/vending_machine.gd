class_name VendingMachine
extends OperableInterface

@export var available_items : Array[Item]
@export var server_vending_machine : bool = false
@export var server_room: ServerRoom

@onready var shelves: Node3D = $Shelves
@onready var selection_container: VBoxContainer = $SubViewportContainer/SubViewport/Menu/SelectionContainer
@onready var selection_button: VendingSelection = $SubViewportContainer/SubViewport/Menu/SelectionContainer/Selection
@onready var drop_location: Node3D = $DropLocation
@onready var balance_label: Label = $SubViewportContainer/SubViewport/Menu/BalanceLabel
@onready var collision_shape_3d: CollisionShape3D = $CollisionShape3D
@onready var sound: AudioStreamPlayer = $SubViewportContainer/SubViewport/Menu/Sound

var selection : VendingSelection

func _ready() -> void:
	super._ready()
	var template_viewer := selection_button.get_node_or_null("ItemViewer") as SubViewportContainer
	if template_viewer:
		template_viewer.stretch = false
	selection = selection_button.duplicate()
	selection_button.queue_free()
	stock_shelves()
	stock_menu()

func _exit_tree() -> void:
	if is_instance_valid(selection) and not selection.is_inside_tree():
		selection.free()
		selection = null

func _process(delta: float) -> void:
	super._process(delta)
	if PLAYER:
		balance_label.text = "Bal: ü" + str(PLAYER.balance)
	if server_vending_machine and server_room:
		if server_room.current_floor % 5 != 0:
			collision_shape_3d.disabled = true
			hide()
		else:
			collision_shape_3d.disabled = false
			show()

func _copy_drop_mesh(item: Item) -> MeshInstance3D:
	var temp_drop := item.drop.instantiate()
	var copied := temp_drop.mesh.duplicate() as MeshInstance3D
	temp_drop.free()
	return copied

func stock_shelves() -> void:
	for child in shelves.get_children():
		var item: Item = available_items[child.get_index()]
		if item:
			var mesh := _copy_drop_mesh(item)
			var mesh_scale = 1.0
			if item.custom_data.has("vending_machine_scale"):
				mesh_scale = item.custom_data["vending_machine_scale"]
			mesh.scale = Vector3.ONE * mesh_scale
			for spot in child.get_children():
				spot.add_child(mesh.duplicate())
			mesh.free()

func stock_menu() -> void:
	var unique_items := unique_array(available_items)
	for item in unique_items:
		if item:
			var new_selection : VendingSelection = selection.duplicate()
			var new_viewer := new_selection.get_node_or_null("ItemViewer") as SubViewportContainer
			if new_viewer:
				new_viewer.stretch = true
			var mesh := _copy_drop_mesh(item)
			new_selection.item = item
			new_selection.setup(self, sound)
			selection_container.add_child(new_selection)
			new_selection.item_holder.add_child(mesh)
			new_selection.label.text = item.title

func unique_array(arr: Array) -> Array:
	var dict := {}
	for a in arr:
		dict[a] = 1
	return dict.keys()

func buy_item(item : Item) -> void:
	var new_drop = item.drop.instantiate()
	new_drop.item = item.duplicate()
	if new_drop.item.custom_data and new_drop.item.custom_data.has("level"):
		new_drop.item.custom_data["level"] = 1.0
	get_tree().root.add_child(new_drop)
	new_drop.global_position = drop_location.global_position
