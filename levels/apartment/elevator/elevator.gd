class_name Elevator
extends Node3D

@onready var call_elevator_button: Interactable = $CallElevatorButton
@onready var elevator_door_left: MeshInstance3D = $Elevator/ElevatorDoorLeft
@onready var elevator_door_right: MeshInstance3D = $Elevator/ElevatorDoorRight
@onready var buttons: OperableInterface = $Elevator/Buttons
@onready var elevator_interface: Control = $Elevator/Buttons/SubViewportContainer/SubViewport/ElevatorInterface
@onready var label_outside: Label3D = $LabelOutside
@onready var label_inside: Label3D = $Elevator/LabelInside
@onready var elevator_mesh: MeshInstance3D = $Elevator
@onready var area_3d: Area3D = $Area3D
@onready var omni_light_3d: OmniLight3D = $Elevator/FlourescentLight/OmniLight3D
@onready var keep_in: CollisionShape3D = $StaticBody3D/KeepIn
@onready var elevator_door_open: AudioStreamPlayer3D = $ElevatorDoorOpen
@onready var elevator_button: AudioStreamPlayer3D = $ElevatorButton
@export var floors : Dictionary
@export var station_floor : int
@export var curr_floor : int
@export var target_floor : int
@export var door_to_lock : Door
@export var floor_labels : FloorLabels
@export var server_room : ServerRoom
@onready var elevator_ride: AudioStreamPlayer3D = $ElevatorRide

signal player_arrived(station_floor: int)
signal player_departed

var in_transit : bool
var shaking : bool = false
var player : Player
var left_door_start_pos : Vector3
var right_door_start_pos : Vector3
var _player_inside : bool = false
var _last_label_key : Vector3i = Vector3i(-1, -1, -1)

func _ready() -> void:
	if Global.level and is_instance_valid(Global.level):
		player = Global.level.player
	if player:
		player.INTERACTION_RAY.interaction.connect(on_interaction)
	left_door_start_pos = elevator_door_left.position
	right_door_start_pos = elevator_door_right.position
	buttons.elevator = self
	elevator_interface.elevator = self
	elevator_interface.new_job.connect(call_elevator_to_floor)
	area_3d.body_entered.connect(_on_area_body_entered)
	area_3d.body_exited.connect(_on_area_body_exited)
	_player_inside = player != null and area_3d.get_overlapping_bodies().has(player)
	omni_light_3d.visible = _player_inside

func _on_area_body_entered(body: Node3D) -> void:
	if body == player:
		_player_inside = true
		omni_light_3d.show()

func _on_area_body_exited(body: Node3D) -> void:
	if body == player:
		_player_inside = false
		omni_light_3d.hide()

func initialize(sf) -> void:
	station_floor = sf
	target_floor = sf
	var rand_floor = randi_range(2, 20)
	if rand_floor == sf:
		curr_floor = rand_floor + 8
	else:
		curr_floor = rand_floor
	transform_elevator_position()

func on_interaction(interactable) -> void:
	if interactable == call_elevator_button:
		call_elevator_to_floor(station_floor)

func call_elevator_to_floor(targ_floor) -> void:
	if player.STATE_MACHINE.CURRENT_STATE is OperatingPlayerState:
		player.STATE_MACHINE.CURRENT_STATE.begin_exit()
	if !in_transit:
		elevator_button.play()
		in_transit = true
		close_doors()
		await get_tree().create_timer(3, false).timeout
		if area_3d.get_overlapping_bodies().has(player):
			shaking = true
			if !elevator_ride.playing:
				elevator_ride.play()
		while curr_floor > targ_floor:
			in_transit = true
			await get_tree().create_timer(0.2, false).timeout
			curr_floor -= 1
		while curr_floor < targ_floor:
			in_transit = true
			await get_tree().create_timer(0.3, false).timeout
			curr_floor += 1
		if curr_floor == targ_floor:
			station_floor = targ_floor
			transform_elevator_position()
			shaking = false
			omni_light_3d.light_energy = 0.2
			await get_tree().create_timer(0.5, false).timeout
			open_doors()

func transform_elevator_position() -> void:
	if floors.has(station_floor):
		var new_pos_vector = floors[station_floor] - global_position
		global_position = floors[station_floor]
		player.global_position += new_pos_vector
		if door_to_lock:
			door_to_lock.locked = false
	else:
		var new_pos_vector = floors["other"] - global_position
		global_position = floors["other"]
		player.global_position += new_pos_vector
		if door_to_lock:
			door_to_lock.locked = true
		if door_to_lock and door_to_lock.open:
			door_to_lock.toggle_door()
	if floor_labels:
		floor_labels.update_labels(station_floor)
	if server_room:
		server_room.to_floor(station_floor)

func open_doors() -> void:
	elevator_door_open.play()
	keep_in.disabled = true
	elevator_ride.stop()
	if area_3d.get_overlapping_bodies().has(player):
		for light in get_tree().get_nodes_in_group("light"):
			light.un_dim(2)
		player_arrived.emit(station_floor)
	var tween = create_tween().set_trans(Tween.TRANS_LINEAR).set_parallel(true)
	tween.tween_property(elevator_door_left, "position:x", left_door_start_pos.x - 0.9, 2)
	tween.tween_property(elevator_door_right, "position:x", right_door_start_pos.x + 0.9, 2)
	in_transit = false

func close_doors() -> void:
	keep_in.disabled = false
	if area_3d.get_overlapping_bodies().has(player):
		for light in get_tree().get_nodes_in_group("light"):
			light.dim(2)
		player_departed.emit()
	var tween = create_tween().set_trans(Tween.TRANS_LINEAR).set_parallel(true)
	tween.tween_property(elevator_door_left, "position:x", left_door_start_pos.x, 2)
	tween.tween_property(elevator_door_right, "position:x", right_door_start_pos.x, 2)
	
func _process(delta: float) -> void:
	var key := Vector3i(1 if in_transit else 0, curr_floor, target_floor)
	if key != _last_label_key:
		_last_label_key = key
		set_label_string()
	if omni_light_3d.visible != _player_inside:
		omni_light_3d.visible = _player_inside

func _physics_process(delta: float) -> void:
	if shaking:
		var random_pos_offset : Vector3
		random_pos_offset.x = randf_range(-0.05, 0.05)
		random_pos_offset.y = randf_range(-0.05, 0.05)
		random_pos_offset.z = randf_range(-0.05, 0.05)
		elevator_mesh.position = lerp(elevator_mesh.position, random_pos_offset, delta * 10)
		omni_light_3d.light_energy = randf_range(1.5, 2.1)
	else:
		omni_light_3d.light_energy = lerpf(omni_light_3d.light_energy, 2, delta)
		elevator_mesh.position = lerp(elevator_mesh.position, Vector3.ZERO, delta * 8)

func set_label_string() -> void:
	var direction : String = ""
	var spacing : String = ""
	
	if in_transit:
		if curr_floor < target_floor:
			direction = "▲"
		elif curr_floor > target_floor:
			direction = "▼"
		else:
			direction = "■"
	else:
		direction = "■"
		
	if curr_floor < 10:
		spacing = "   "
	elif curr_floor < 100:
		spacing = "  "
	else:
		spacing = " "
	
	label_inside.text = direction + spacing + str(curr_floor)
	label_outside.text = label_inside.text
