extends Application

@onready var label: Label = $VBoxContainer/Label

func _process(delta: float) -> void:
	label.text = desktop_os.time_string
