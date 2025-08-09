extends App

@onready var label: Label = $Label

func _process(delta: float) -> void:
	super._process(delta)
	if player:
		label.text = "ü" + str(player.balance)
