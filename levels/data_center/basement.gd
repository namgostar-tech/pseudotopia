class_name Basement
extends Area3D

@export var catwalk : Catwalk

@export var tuesday : PackedScene
@export var wednesday : PackedScene
@export var thursday : PackedScene
@export var friday : PackedScene

func _ready() -> void:
	match Global.day:
		Global.DAYS.TUESDAY:
			var tuesday_catwalk = tuesday.instantiate()
			add_child(tuesday_catwalk)
			catwalk = tuesday_catwalk
		Global.DAYS.WEDNESDAY:
			var wednesday_catwalk = wednesday.instantiate()
			add_child(wednesday_catwalk)
			catwalk = wednesday_catwalk
		Global.DAYS.THURSDAY:
			var thursday_catwalk = thursday.instantiate()
			add_child(thursday_catwalk)
			catwalk = thursday_catwalk
		Global.DAYS.FRIDAY:
			var friday_catwalk = friday.instantiate()
			add_child(friday_catwalk)
			catwalk = friday_catwalk
