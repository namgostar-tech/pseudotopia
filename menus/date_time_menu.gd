extends Control

@onready var day: Label = $Day
@onready var time: Label = $Day/Time

func _ready() -> void:
	if Global.global_save_dict != {}:
		match Global.day:
			Global.DAYS.MONDAY:
				day.text = "Monday"
			Global.DAYS.TUESDAY:
				day.text = "Tuesday"
			Global.DAYS.WEDNESDAY:
				day.text = "Wednesday"
			Global.DAYS.THURSDAY:
				day.text = "Thursday"
			Global.DAYS.FRIDAY:
				day.text = "Friday"
			Global.DAYS.SATURDAY:
				day.text = "Saturday"
			Global.DAYS.SUNDAY:
				day.text = "Sunday"
		match Global.global_save_dict["current_scene"]:
			"res://levels/apartment/apartment.tscn":
				if Global.night:
					time.text = "9:00pm"
				else:
					time.text = "7:30am"
			"res://levels/cafe/cafe.tscn":
				if Global.night:
					time.text = "6:08pm"
				else:
					time.text = "7:50am"
			"res://levels/data_center/data_center.tscn":
				time.text = "7:58am"
	day.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var tween = get_tree().create_tween().set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)
	tween.tween_property(day, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1)
	await get_tree().create_timer(3).timeout
	var tween2 = get_tree().create_tween().set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)
	tween2.tween_property(day, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1)
	await get_tree().create_timer(1.1).timeout
	if Global.load_global():
		get_tree().change_scene_to_file(Global.load_global()["current_scene"])
	else:
		get_tree().change_scene_to_file("res://levels/apartment/apartment.tscn")
