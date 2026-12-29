class_name GameTime
extends RefCounted

## Formats game clock Vector2(minutes, hours) as a 12-hour clock string.
static func format(time: Vector2) -> String:
	var display_hour := int(time.y) % 12
	if display_hour == 0:
		display_hour = 12
	if time.x < 10:
		return str(display_hour) + ":0" + str(int(time.x))
	return str(display_hour) + ":" + str(int(time.x))

static func period(time: Vector2) -> String:
	if time.y > 11:
		return "PM"
	return "AM"

static func format_with_period(time: Vector2) -> String:
	return format(time) + " " + period(time)
