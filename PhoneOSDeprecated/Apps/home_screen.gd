class_name HomeScreenDeprecated
extends App

@export var lock_screen : PackedScene
@export var test_app : PackedScene

func _physics_process(delta):
	pass

func blur():
	var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_parallel(true)
	tween.tween_property(material, "shader_parameter/radius", 8.0, 0.6)
	tween.tween_property(material, "shader_parameter/brightness", 0.6, 0.6)

func unblur():
	var tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).set_parallel(true)
	tween.tween_property(material, "shader_parameter/brightness", 1.0, 0.6)
	tween.tween_property(material, "shader_parameter/radius", 0.0, 0.6)


func _on_button_pressed() -> void:
	phone_os.open_app(test_app.instantiate())
