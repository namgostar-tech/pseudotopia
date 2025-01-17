class_name AppButton
extends TextureButton

@onready var home_screen: Control = $"../.."

@export var app_scene : PackedScene
@export var app_name : StringName

func _on_pressed() -> void:
	home_screen.phone_os.open_app(app_scene, app_name)
