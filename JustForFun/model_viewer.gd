extends Node3D
	
@onready var camera_origin: Node3D = $CameraOrigin
@onready var camera_3d: Camera3D = $CameraOrigin/Camera3D
@onready var name_label: Label = $Name
@onready var date_label: Label = $Date
@onready var time_label: Label = $Time
@onready var path_label: Label = $Path
@onready var delta_label: Label = $Delta
@onready var pos_label: Label = $Pos
@onready var rot_label: Label = $Rot

func _physics_process(delta: float) -> void:
	camera_origin.rotation.y -= delta * 0.3

func _process(delta: float) -> void:
	delta_label.text = "delta(" + str(delta + randf_range(0.0001, -0.0001)) + ")"
	date_label.text = Time.get_date_string_from_system()
	time_label.text = Time.get_time_string_from_system()
	pos_label.text = "pos" + str(camera_3d.global_position)
	rot_label.text = "rot" + str(camera_3d.global_rotation)
