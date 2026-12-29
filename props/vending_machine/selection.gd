class_name VendingSelection
extends Button

@onready var item_viewer: ItemViewer = $ItemViewer
@onready var item_holder: ItemHolder = $ItemViewer/SubViewport/ItemHolder
@onready var label: Label = $Label
var vending_machine: VendingMachine
var sound: AudioStreamPlayer

var mouse_over : bool

var item : Item

func setup(p_machine: VendingMachine, p_sound: AudioStreamPlayer) -> void:
	vending_machine = p_machine
	sound = p_sound

func _ready() -> void:
	mouse_entered.connect(mouse_enter)
	mouse_exited.connect(mouse_exit)
	pressed.connect(pressed_buy_item)

func mouse_enter() -> void:
	mouse_over = true
	label.text = str(item.price)
	if Global.level and Global.level.player and item.price > Global.level.player.balance:
		modulate = Color.INDIAN_RED
		disabled = true
	else:
		modulate = Color.WHITE
		disabled = false

func mouse_exit() -> void:
	mouse_over = false
	label.text = item.title
	modulate = Color.WHITE
	disabled = false

func pressed_buy_item() -> void:
	if Global.level and Global.level.player and item.price <= Global.level.player.balance:
		Global.level.player.balance -= item.price
		vending_machine.buy_item(item)
		sound.play()
