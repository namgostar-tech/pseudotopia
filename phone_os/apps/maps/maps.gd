extends App

@onready var disclaimer: Panel = $Disclaimer
@onready var destinations: Panel = $Destinations
@onready var utopi_apartments: Button = $Destinations/UtopiApartments
@onready var utopi_data_center: Button = $Destinations/UtopiDataCenter
@onready var cafe_sairas: Button = $Destinations/CafeSairas

func _process(delta) -> void:
	super._process(delta)
	if player.operable and player.operable is Vehicle:
		destinations.show()
		disclaimer.hide()
	else:
		destinations.hide()
		disclaimer.show()
	if visible and TaskManager.can_travel() and Global.level and is_instance_valid(Global.level):
		if Global.night:
			match Global.level.scene_file_path:
				LevelRegistry.APARTMENT:
					utopi_apartments.disabled = true
					utopi_data_center.disabled = true
					cafe_sairas.disabled = true
				LevelRegistry.DATA_CENTER:
					utopi_apartments.disabled = true
					utopi_data_center.disabled = true
					cafe_sairas.disabled = false
				LevelRegistry.CAFE:
					utopi_apartments.disabled = false
					utopi_data_center.disabled = true
					cafe_sairas.disabled = true
		else:
			match Global.level.scene_file_path:
				LevelRegistry.APARTMENT:
					utopi_apartments.disabled = true
					utopi_data_center.disabled = true
					cafe_sairas.disabled = false
				LevelRegistry.DATA_CENTER:
					utopi_apartments.disabled = true
					utopi_data_center.disabled = true
					cafe_sairas.disabled = true
				LevelRegistry.CAFE:
					utopi_apartments.disabled = true
					utopi_data_center.disabled = false
					cafe_sairas.disabled = true
	else:
		utopi_apartments.disabled = true
		utopi_data_center.disabled = true
		cafe_sairas.disabled = true

func _on_utopi_apartments_pressed() -> void:
	Global.change_to_scene(LevelRegistry.APARTMENT)

func _on_utopi_data_center_pressed() -> void:
	Global.change_to_scene(LevelRegistry.DATA_CENTER)

func _on_cafe_sairas_pressed() -> void:
	Global.change_to_scene(LevelRegistry.CAFE)
