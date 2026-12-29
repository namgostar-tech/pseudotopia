class_name App
extends Control

var mod = 0.0
var player : Player

func _ready() -> void:
	player = Global.level.player if Global.level else null

func _init() -> void:
	hide()

func _process(delta : float) -> void:
	modulate = Color(1.0, 1.0, 1.0, mod)

func open() -> void:
	show()
	var tween = create_tween()
	tween.tween_property(self, "mod", 1.0, 0.2)

func close() -> void:
	var tween = create_tween()
	tween.tween_property(self, "mod", 0.0, 0.2)
	tween.tween_callback(hide)
