extends Node3D

@export var mesh : MeshInstance3D
@export var screen_size : Vector2i

@onready var sub_viewport_container: SubViewportContainer = $SubViewportContainer
@onready var sub_viewport: SubViewport = $SubViewportContainer/SubViewport
@onready var camera_origin: Node3D = $SubViewportContainer/SubViewport/CameraOrigin
@onready var camera_3d: Camera3D = $SubViewportContainer/SubViewport/CameraOrigin/Camera3D
@onready var name_label: Label = $Control/Name
@onready var barcode: Label = $Control/Name/Barcode
@onready var date_label: Label = $Control/DateTime/Date
@onready var time_label: Label = $Control/DateTime/Time
@onready var path_label: Label = $Control/Path
@onready var delta_label: Label = $Control/Values/Delta
@onready var pos_label: Label = $Control/Values/Pos
@onready var rot_label: Label = $Control/Values/Rot
@onready var model_origin: Node3D = $SubViewportContainer/SubViewport/ModelOrigin
@onready var min_crosshair: Line2D = $SubViewportContainer/SubViewport/MinCrosshair
@onready var max_crosshair: Line2D = $SubViewportContainer/SubViewport/MaxCrosshair
@onready var mesh_instance_3d: MeshInstance3D = $SubViewportContainer/SubViewport/MeshInstance3D
@onready var bounding_box: Panel = $SubViewportContainer/SubViewport/BoundingBox
@onready var line_to_center: Line2D = $SubViewportContainer/SubViewport/LineToCenter
@onready var bounds_label: Label = $SubViewportContainer/SubViewport/BoundingBox/Label

var model : Node3D
var bounds : Vector4

func _ready() -> void:
	#DisplayServer.window_set_size(screen_size)
	#DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	#get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	#get_viewport().content_scale_size = screen_size
	model = model_origin.get_child(0)
	var tween = get_tree().create_tween().set_parallel(false)
	tween.tween_property(camera_origin, "rotation_degrees:y", 360, 30)
	await tween.finished
	get_tree().quit()

func _physics_process(delta: float) -> void:
	bounds = get_bounds(mesh)
	min_crosshair.position = Vector2(bounds.x, bounds.y)
	max_crosshair.position = Vector2(bounds.z, bounds.w)
	bounding_box.position = Vector2(bounds.x, bounds.y)
	bounding_box.size = Vector2(bounds.z, bounds.w) - bounding_box.position
	line_to_center.set_point_position(0, sub_viewport.size / 2.0)
	line_to_center.set_point_position(1, bounding_box.position + bounding_box.size / 2.0)
	sub_viewport_container.position = ((screen_size / 2.0) - (bounding_box.position + bounding_box.size / 2.0))

func _process(delta: float) -> void:
	name_label.text = str(model.name) + ".tres"
	barcode.text = str(model.name).replace(" ", "")
	delta_label.text = "delta(" + str(delta + randf_range(0.0001, -0.0001)) + ")"
	date_label.text = Time.get_date_string_from_system()
	time_label.text = Time.get_time_string_from_system()
	path_label.text = ".." + str(model.get_path())
	pos_label.text = "pos" + str(camera_3d.global_position)
	rot_label.text = "rot" + str(camera_3d.global_rotation)
	bounds_label.text = "bounds" + str(Vector4i(bounds))

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		get_tree().change_scene_to_file("res://menus/main_menu.tscn")

func get_bounds(mesh : MeshInstance3D) -> Vector4:
	var min : Vector2 = screen_size / 2.0
	var max : Vector2 = screen_size / 2.0
	for vert in mesh.mesh.get_faces():
		var unproj : Vector2 = camera_3d.unproject_position(vert * mesh.scale)
		if unproj.x < min.x:
			min.x = unproj.x
		if unproj.x > max.x:
			max.x = unproj.x
		if unproj.y < min.y:
			min.y = unproj.y
		if unproj.y > max.y:
			max.y = unproj.y
	return Vector4(min.x, min.y, max.x, max.y)
