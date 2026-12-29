class_name SecurityCamera
extends Node3D

@onready var viewport: SubViewport = $SubViewport
@onready var camera: Camera3D = $Camera/Camera3D
@onready var disabled_screen: ColorRect = $SubViewport/DisabledScreen

@export var server_room : ServerRoom
@export var camera_disabled : bool = false

var cam_rot_at_start
var cam_pos_at_start

func _ready() -> void:
	camera.reparent(viewport)
	cam_rot_at_start = camera.rotation
	cam_pos_at_start = camera.position

func _process(delta) -> void:
	disabled_screen.visible = camera_disabled
