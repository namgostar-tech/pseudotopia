extends Node3D
	
@onready var camera_origin: Node3D = $CameraOrigin
@onready var camera_3d: Camera3D = $CameraOrigin/Camera3D
@onready var name_label: Label = $Control/Name
@onready var date_label: Label = $Control/DateTime/Date
@onready var time_label: Label = $Control/DateTime/Time
@onready var path_label: Label = $Control/Path
@onready var delta_label: Label = $Control/Values/Delta
@onready var pos_label: Label = $Control/Values/Pos
@onready var rot_label: Label = $Control/Values/Rot
@onready var model_origin: Node3D = $ModelOrigin

var model : Node3D

func _ready() -> void:
	model = model_origin.get_child(0)

func _physics_process(delta: float) -> void:
	camera_origin.rotation.y -= delta * 0.3

func _process(delta: float) -> void:
	name_label.text = model.name
	delta_label.text = "delta(" + str(delta + randf_range(0.0001, -0.0001)) + ")"
	date_label.text = Time.get_date_string_from_system()
	time_label.text = Time.get_time_string_from_system()
	path_label.text = ".." + str(model.get_path())
	pos_label.text = "pos" + str(camera_3d.global_position)
	rot_label.text = "rot" + str(camera_3d.global_rotation)
