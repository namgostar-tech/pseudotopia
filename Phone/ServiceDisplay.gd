extends DynamicIslandButton

@export var service_icons : Array
@export_range(0.0, 1.0, 0.01) var service_strength : float = 1.0

@onready var battery_icon = $BatteryIcon
@onready var label = $Label

func _process(delta):
	super._process(delta)
	if service_strength == 0.0:
		battery_icon.texture = service_icons[3]
		label.text = "🛇"
	elif service_strength <= 0.4:
		battery_icon.texture = service_icons[2]
		label.text = "5G"
	elif service_strength <= 0.8:
		battery_icon.texture = service_icons[1]
		label.text = "5G"
	else:
		battery_icon.texture = service_icons[0]
		label.text = "5G"
