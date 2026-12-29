class_name ApplicationButton
extends Button

signal application_pressed

@export var always_visible : bool = true
@export var application_name : String
@export var application : PackedScene
@export var label : Label
@export var icon_texture_rect : TextureRect
@export var icon_texture : Texture2D
@export var desktop_os : DesktopOS

func _on_pressed() -> void:
	application_pressed.emit(self)

func _process(delta) -> void:
	if always_visible:
		show()
	else:
		var is_in_use : bool = false
		for child in desktop_os.applications.get_children():
			if child is ApplicationContainer and child.application == application:
				is_in_use = true
				break
		visible = is_in_use

func _ready() -> void:
	if label:
		label.text = application_name
		
	if icon_texture_rect:
		icon_texture_rect.texture = icon_texture
	else:
		icon = icon_texture
	
