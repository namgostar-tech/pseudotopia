class_name LevelRegistry
extends RefCounted

## Single source of truth for playable level and transition scene paths.
const APARTMENT: String = "res://levels/apartment/apartment.tscn"
const CAFE: String = "res://levels/cafe/cafe.tscn"
const DATA_CENTER: String = "res://levels/data_center/data_center.tscn"
const THE_END: String = "res://levels/the_end/the_end.tscn"
const DATE_TIME: String = "res://menus/date_time.tscn"
const MAIN_MENU: String = "res://menus/main_menu.tscn"

const PLAYABLE_LEVELS: Array[String] = [APARTMENT, CAFE, DATA_CENTER]


static func is_playable_level(scene_path: String) -> bool:
	return scene_path in PLAYABLE_LEVELS


static func time_label_for(scene_path: String, is_night: bool) -> String:
	match scene_path:
		APARTMENT:
			return "9:00pm" if is_night else "7:30am"
		CAFE:
			return "6:08pm" if is_night else "7:50am"
		DATA_CENTER:
			return "7:58am"
		_:
			return ""
