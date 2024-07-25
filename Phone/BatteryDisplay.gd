extends DynamicIslandButton

@onready var battery_icon = $BatteryIcon
@onready var battery_bar = $BatteryIcon/BatteryBar
@onready var label = $Label

func _process(delta):
	super._process(delta)
	battery_bar.value = phone_os.battery
	label.text = str(int(phone_os.battery)) + "%"
	
