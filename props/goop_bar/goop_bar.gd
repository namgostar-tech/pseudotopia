class_name GoopBar
extends Drop

@export var battery_level_textures : Array[Texture2D]
@export var blinker_textures : Array[Texture2D]

var blinking : bool = false
var blink_state : bool = false

func _process(delta) -> void:
	if PLAYER and !PLAYER.VAPE_TIMEOUT.is_stopped() and get_parent() is Hand:
		if !blinking:
			blinking = true
			play_blinker_animation()
	else:
		update_texture_by_battery_level()
		blinking = false

func play_blinker_animation() -> void:
	if blinking and blinker_textures.size() == 2:
		await get_tree().create_timer(0.2).timeout
		if blink_state:
			blink_state = false
			mesh.material_override.set_shader_parameter("texture_albedo", blinker_textures[0])
		else:
			blink_state = true
			mesh.material_override.set_shader_parameter("texture_albedo", blinker_textures[1])
		play_blinker_animation()

func update_texture_by_battery_level() -> void:
	var battery_level_int : int = 7
	if item and item.custom_data and item.custom_data.has("level"):
		if item.custom_data["level"] > 0.833:
			battery_level_int = 6
		elif item.custom_data["level"] > 0.666:
			battery_level_int = 5
		elif item.custom_data["level"] > 0.5:
			battery_level_int = 4
		elif item.custom_data["level"] > 0.333:
			battery_level_int = 3
		elif item.custom_data["level"] > 0.166:
			battery_level_int = 2
		elif item.custom_data["level"] > 0.0:
			battery_level_int = 1
		else:
			battery_level_int = 0
	if battery_level_textures.size() == 8:
		mesh.material_override.set_shader_parameter("texture_albedo", battery_level_textures[battery_level_int])
