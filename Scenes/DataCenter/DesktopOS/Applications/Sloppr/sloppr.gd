extends Application

@onready var sloppr: App = $Sloppr

func _ready() -> void:
	sloppr.open()
