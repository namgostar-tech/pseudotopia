extends ScrollContainer

@onready var texture_rect: TextureRect = $TextureRect

func _process(delta: float) -> void:
	texture_rect.custom_minimum_size.x = size.x
