extends Control

@onready var a: Button = $A
@onready var b: Button = $B
@onready var c: Button = $C
@export var index_a: StockIndex
@export var index_b: StockIndex
@export var index_c: StockIndex
@export var stocks: Control

func _ready() -> void:
	a.toggled.connect(a_toggled)
	b.toggled.connect(b_toggled)
	c.toggled.connect(c_toggled)

func a_toggled(toggled_on) -> void:
	if toggled_on:
		b.button_pressed = false
		c.button_pressed = false
		stocks.current_index_displayed = index_a
		index_a.get_parent().show()
		index_b.get_parent().hide()
		index_c.get_parent().hide()

func b_toggled(toggled_on) -> void:
	if toggled_on:
		a.button_pressed = false
		c.button_pressed = false
		stocks.current_index_displayed = index_b
		index_a.get_parent().hide()
		index_b.get_parent().show()
		index_c.get_parent().hide()

func c_toggled(toggled_on) -> void:
	if toggled_on:
		a.button_pressed = false
		b.button_pressed = false
		stocks.current_index_displayed = index_c
		index_a.get_parent().hide()
		index_b.get_parent().hide()
		index_c.get_parent().show()
		
