extends App

@onready var disclaimer: Panel = $Disclaimer
@onready var destinations: Panel = $Destinations
@onready var utopi_apartments: Button = $Destinations/UtopiApartments
@onready var utopi_data_center: Button = $Destinations/UtopiDataCenter
@onready var cafe_sairas: Button = $Destinations/CafeSairas

func _process(delta):
	super._process(delta)
	if player.operable and player.operable is Vehicle:
		destinations.show()
		disclaimer.hide()
	else:
		destinations.hide()
		disclaimer.show()
	if visible and TaskManager.can_travel():
		if Global.night:
			match get_tree().current_scene.scene_file_path:
				"res://levels/apartment/apartment.tscn":
					utopi_apartments.disabled = true
					utopi_data_center.disabled = true
					cafe_sairas.disabled = true
				"res://levels/data_center/data_center.tscn":
					utopi_apartments.disabled = true
					utopi_data_center.disabled = true
					cafe_sairas.disabled = false
				"res://levels/cafe/cafe.tscn":
					utopi_apartments.disabled = false
					utopi_data_center.disabled = true
					cafe_sairas.disabled = true
		else:
			match get_tree().current_scene.scene_file_path:
				"res://levels/apartment/apartment.tscn":
					utopi_apartments.disabled = true
					utopi_data_center.disabled = true
					cafe_sairas.disabled = false
				"res://levels/data_center/data_center.tscn":
					utopi_apartments.disabled = true
					utopi_data_center.disabled = true
					cafe_sairas.disabled = true
				"res://levels/cafe/cafe.tscn":
					utopi_apartments.disabled = true
					utopi_data_center.disabled = false
					cafe_sairas.disabled = true
	else:
		utopi_apartments.disabled = true
		utopi_data_center.disabled = true
		cafe_sairas.disabled = true

func _on_utopi_apartments_pressed() -> void:
	Global.change_to_scene("res://levels/apartment/apartment.tscn")

func _on_utopi_data_center_pressed() -> void:
	Global.change_to_scene("res://levels/data_center/data_center.tscn")

func _on_cafe_sairas_pressed() -> void:
	Global.change_to_scene("res://levels/cafe/cafe.tscn")
