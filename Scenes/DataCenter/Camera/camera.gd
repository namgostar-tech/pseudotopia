class_name SecurityCamera
extends Node3D

@onready var viewport: SubViewport = $SubViewport
@onready var camera: Camera3D = $Camera/Camera3D

@export var server_room : ServerRoom

var cam_rot_at_start
var cam_pos_at_start

func _ready() -> void:
	camera.reparent(viewport)
	cam_rot_at_start = camera.rotation
	cam_pos_at_start = camera.position
