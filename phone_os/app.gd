class_name App
extends Control

var mod = 0.0
var player : Player

func _ready():
	player = Global.level.player if Global.level else null

func _init():
	hide()

func _process(delta : float):
	modulate = Color(1.0, 1.0, 1.0, mod)

func open():
	show()
	var tween = create_tween()
	tween.tween_property(self, "mod", 1.0, 0.2)

func close():
	var tween = create_tween()
	tween.tween_property(self, "mod", 0.0, 0.2)
	tween.tween_callback(hide)
