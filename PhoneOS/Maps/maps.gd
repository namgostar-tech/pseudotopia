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
				"res://Scenes/Apartment/Apartment.tscn":
					utopi_apartments.disabled = true
					utopi_data_center.disabled = true
					cafe_sairas.disabled = true
				"res://Scenes/DataCenter/DataCenter.tscn":
					utopi_apartments.disabled = true
					utopi_data_center.disabled = true
					cafe_sairas.disabled = false
				"res://Scenes/Cafe/Cafe.tscn":
					utopi_apartments.disabled = false
					utopi_data_center.disabled = true
					cafe_sairas.disabled = true
		else:
			match get_tree().current_scene.scene_file_path:
				"res://Scenes/Apartment/Apartment.tscn":
					utopi_apartments.disabled = true
					utopi_data_center.disabled = true
					cafe_sairas.disabled = false
				"res://Scenes/DataCenter/DataCenter.tscn":
					utopi_apartments.disabled = true
					utopi_data_center.disabled = true
					cafe_sairas.disabled = true
				"res://Scenes/Cafe/Cafe.tscn":
					utopi_apartments.disabled = true
					utopi_data_center.disabled = false
					cafe_sairas.disabled = true
	else:
		utopi_apartments.disabled = true
		utopi_data_center.disabled = true
		cafe_sairas.disabled = true

func _on_utopi_apartments_pressed() -> void:
	#get_tree().current_scene.save_data()
	Global.change_to_scene("res://Scenes/Apartment/Apartment.tscn")

func _on_utopi_data_center_pressed() -> void:
	#get_tree().current_scene.save_data()
	Global.change_to_scene("res://Scenes/DataCenter/DataCenter.tscn")

func _on_cafe_sairas_pressed() -> void:
	#get_tree().current_scene.save_data()
	Global.change_to_scene("res://Scenes/Cafe/Cafe.tscn")
