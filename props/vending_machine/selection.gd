class_name VendingSelection
extends Button

@onready var item_viewer: ItemViewer = $ItemViewer
@onready var item_holder: ItemHolder = $ItemViewer/SubViewport/ItemHolder
@onready var label: Label = $Label
@onready var vending_machine: VendingMachine = $"../../../../.."
@onready var sound: AudioStreamPlayer = $"../../Sound"

var mouse_over : bool

var item : Item

func _ready():
	mouse_entered.connect(mouse_enter)
	mouse_exited.connect(mouse_exit)
	pressed.connect(pressed_buy_item)

func mouse_enter():
	mouse_over = true
	label.text = str(item.price)
	if item.price > get_tree().current_scene.player.balance:
		modulate = Color.INDIAN_RED
		disabled = true
	else:
		modulate = Color.WHITE
		disabled = false

func mouse_exit():
	mouse_over = false
	label.text = item.title
	modulate = Color.WHITE
	disabled = false

func pressed_buy_item():
	if item.price <= get_tree().current_scene.player.balance:
		get_tree().current_scene.player.balance -= item.price
		vending_machine.buy_item(item)
		sound.play()
