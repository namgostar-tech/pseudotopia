class_name ServerRoom
extends Node3D

@onready var server_floor_sign_label: Label3D = $ServerFloorSign/Label3D
@onready var area_3d: Area3D = $Area3D
@onready var fans: Node3D = $Fans

@export var data_center: DataCenter
@export var security_camera : SecurityCamera

var current_floor : int
var player : Player
var elevator : Elevator
var workstation : OperableInterface
var player_on_floor : bool = false

func _ready() -> void:
	player = data_center.player
	elevator = data_center.elevator
	workstation = data_center.workstation
	await get_tree().create_timer(2).timeout
	to_floor(workstation.desktop_os.server_room_floor_selected, true)

func to_floor(floor_int : int, on_ready : bool = false) -> void:
	current_floor = floor_int
	server_floor_sign_label.text = "Floor " + str(current_floor)
	if !on_ready:
		security_camera.camera.rotation = security_camera.cam_rot_at_start * get_quat_offset(floor_int)
		security_camera.camera.position = security_camera.cam_pos_at_start + get_pos_offset(floor_int)
		hide_random_fans(floor_int)
		
func _on_area_3d_body_entered(body: Node3D) -> void:
	if body == player:
		to_floor(elevator.station_floor)
		player_on_floor = true

func _on_area_3d_body_exited(body: Node3D) -> void:
	if body == player:
		to_floor(workstation.desktop_os.server_room_floor_selected)
		player_on_floor = false

func get_quat_offset(int_seed: int) -> Quaternion:
	if int_seed != 2:
		var rng = RandomNumberGenerator.new()
		rng.seed = int_seed

		var x_angle = (rng.randf() * 0.02) - 0.01
		var y_angle = (rng.randf() * 0.02) - 0.01
		var z_angle = (rng.randf() * 0.02) - 0.01

		var x_rot = Quaternion(Vector3(1, 0, 0), x_angle)
		var y_rot = Quaternion(Vector3(0, 1, 0), y_angle)
		var z_rot = Quaternion(Vector3(0, 0, 1), z_angle)
		
		return x_rot * y_rot * z_rot
	else:
		return Quaternion(0, 0, 0, 0)

func get_pos_offset(int_seed: int) -> Vector3:
	if int_seed != 2:
		var rng = RandomNumberGenerator.new()
		rng.seed = int_seed
		
		var z_offset = (rng.randf() * 2) - 1
		var y_offset = rng.randf() - 1
		
		return Vector3(0, y_offset, z_offset)
	else:
		return Vector3.ZERO

func hide_random_fans(int_seed: int) -> void:
	var to_hide_array = generate_random_array(int_seed)
	var fans_array = fans.get_children()
	for i in fans_array:
		i.show()
	for i in to_hide_array:
		fans_array[i].hide()
	
func generate_random_array(int_seed: int) -> Array:
	var rng = RandomNumberGenerator.new()
	rng.seed = int_seed
	var array = []

	var array_length = rng.randi_range(0, 6)

	for _i in array_length:
		var random_number = rng.randi_range(0, 17)
		array.append(random_number)

	return array
