extends Application

@onready var sloppr: App = $Sloppr

func _ready() -> void:
	sloppr.open()

func _process(delta: float) -> void:
	sloppr.disabled = !desktop_os.workstation.in_use
