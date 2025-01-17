class_name ChargingCircle
extends TextureProgressBar

@export var color_gradient : Gradient

@onready var label = $Label

func _process(delta):
	modulate = color_gradient.sample(value / 100.0)
	label.text = str(int(value))
