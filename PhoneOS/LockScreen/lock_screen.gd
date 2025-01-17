extends Control

@onready var phone_os: OperatingSystem = $"../.."
@onready var time: Label = $Time
@onready var day: Label = $Time/Day

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	time.text = phone_os.time_string

func unlock():
	var tween = create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position:y", -340, 0.5)
	tween.tween_callback(phone_os.unlock)

func lock():
	var tween = create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position:y", 0, 0.5)
	tween.tween_callback(phone_os.lock)
