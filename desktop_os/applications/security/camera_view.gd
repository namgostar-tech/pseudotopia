class_name CameraView
extends Control

@onready var texture_rect: TextureRect = $TextureRect
@onready var label: Label = $Panel/Label
@onready var multi_cam: SpinBox = $Panel/MultiCam

@export var viewport : SubViewport
@export var security_cam : SecurityCamera

signal expand

func _ready() -> void:
	label.text = name
	texture_rect.texture.viewport_path = get_path_to(viewport)
	if security_cam.server_room:
		multi_cam.show()
	else:
		multi_cam.hide()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	viewport.size = size

func _on_multi_cam_value_changed(value: float) -> void:
	var data_center := Global.level as DataCenter
	if data_center and data_center.server_room:
		data_center.server_room.to_floor(value)
		var curr_size = size
		size = curr_size - Vector2(5, 5)
		await get_tree().create_timer(0.01).timeout
		size = curr_size

func _on_expand_pressed() -> void:
	expand.emit(self)

func _on_multi_cam_focus_entered() -> void:
	multi_cam.value = 0.0
