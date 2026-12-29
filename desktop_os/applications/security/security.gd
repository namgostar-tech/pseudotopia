extends Application

const CAMERA_VIEW = preload("res://desktop_os/applications/security/camera_view.tscn")

var security_cameras : Array

@onready var grid_container: GridContainer = $GridContainer

var server_room_cam_view
var expanded
var server_cam

func _ready() -> void:
	var data_center := Global.level as DataCenter
	if data_center and data_center.cameras:
		security_cameras = data_center.cameras.get_children()
	for cam in security_cameras:
		if cam.viewport:
			var new_camera_view = CAMERA_VIEW.instantiate()
			new_camera_view.viewport = cam.viewport
			new_camera_view.name = cam.name
			new_camera_view.security_cam = cam
			grid_container.add_child(new_camera_view)
			new_camera_view.expand.connect(expand_view)
			if cam.server_room:
				server_room_cam_view = new_camera_view
				server_cam = cam

func _process(delta) -> void:
	desktop_os.server_room_floor_selected = server_room_cam_view.multi_cam.value
	var data_center := Global.level as DataCenter
	if data_center and int(server_room_cam_view.multi_cam.value) in data_center.disabled_cameras:
		server_cam.camera_disabled = true
	else:
		server_cam.camera_disabled = false

func expand_view(cam_view : CameraView) -> void:
	if expanded:
		expanded = null
		grid_container.columns = 3
		for child in grid_container.get_children():
			child.show()
	else:
		expanded = cam_view
		grid_container.columns = 1
		for child in grid_container.get_children():
			if child != expanded:
				child.hide()
			else:
				child.show()
		
