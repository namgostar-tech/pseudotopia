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
		var saved_scene: String = str(Global.global_save_dict.get("current_scene", ""))
		var time_text := LevelRegistry.time_label_for(saved_scene, Global.night)
		if not time_text.is_empty():
			time.text = time_text
	day.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var tween = get_tree().create_tween().set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)
	tween.tween_property(day, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1)
	await get_tree().create_timer(3).timeout
	var tween2 = get_tree().create_tween().set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_OUT)
	tween2.tween_property(day, "modulate", Color(1.0, 1.0, 1.0, 0.0), 1)
	await get_tree().create_timer(1.1).timeout
	var loaded_global = Global.load_global()
	if loaded_global is Dictionary and loaded_global.has("current_scene"):
		get_tree().change_scene_to_file(loaded_global["current_scene"])
	else:
		get_tree().change_scene_to_file(LevelRegistry.APARTMENT)
