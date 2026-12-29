class_name Catwalk
extends Node3D

@export var economy_lever : Lever
@onready var area_3d: Area3D = $Area3D

func _ready() -> void:
	area_3d.body_entered.connect(on_area_entered)
	economy_lever.flipped_switch.connect(enter_economy_mode)

func on_area_entered(body) -> void:
	if body is Player:
		body.end_jumpscare(true)

func enter_economy_mode(enabled) -> void:
	var data_center := Global.level as DataCenter
	if data_center:
		data_center.enter_economy_mode(enabled)
