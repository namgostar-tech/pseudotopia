class_name FloorLabels
extends Node3D

@onready var floor_label: Label3D = $Floor
@onready var floor_number: Label3D = $FloorNumber
@onready var west: Label3D = $West
@onready var east: Label3D = $East
@onready var south: Label3D = $South

func update_labels(floor_num : int) -> void:
	floor_number.text = str(floor_num)
	west.text = str(floor_num) + " WEST"
	east.text = str(floor_num) + " EAST"
	south.text = str(floor_num) + " SOUTH"
