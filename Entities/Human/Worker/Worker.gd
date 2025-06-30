class_name Worker
extends Entity

enum STATE {WALKING_TO_CHECK_IN,
	WAITING_TO_CHECK_IN,
	WALKING_TO_ELEVATOR,
	LEAVING}

var state = STATE.WALKING_TO_CHECK_IN

var phone : Node3D

@onready var placeholder: Node3D = $Placeholder

@export var worker_identity : WorkerIdentity
@export var server_room : ServerRoom
@export var worker_model_scene : PackedScene
@export var work_stations : Node3D

var work_station : Node3D

func _ready() -> void:
	super._ready()
	if worker_model_scene:
		placeholder.queue_free()
		var new_worker_model : WorkerModelScene = worker_model_scene.instantiate()
		add_child(new_worker_model)
		skeleton = new_worker_model.skeleton
		animation_player = new_worker_model.animation_player
		phone = new_worker_model.phone
		animation_tree.anim_player = animation_tree.get_path_to(animation_player)
	pick_random_work_station()

func pick_random_work_station():
	var in_view : bool = true
	if randf() < 0.2:
		in_view = false
	if in_view:
		var array_scope : int = work_stations.get_child(0).get_child_count() - 1
		work_station = work_stations.get_child(0).get_child(randi_range(0, array_scope))
	else:
		var array_scope : int = work_stations.get_child(1).get_child_count() - 1
		work_station = work_stations.get_child(1).get_child(randi_range(0, array_scope))

func distance_to_work_station() -> float:
	return global_position.distance_to(work_station.global_position)

func is_work_station_in_view() -> bool:
	return work_station and work_station.get_parent().name == "ServerWorkStationsInView"

func _process(delta: float) -> void:
	if !get_tree().current_scene.clocked_in or worker_identity and worker_identity.on_station_floor and server_room.current_floor != worker_identity.stationed:
		hide()
		COLLISION_SHAPE_3D.disabled = true
	else:
		show()
		COLLISION_SHAPE_3D.disabled = false
	if animation_tree["parameters/slopping/add_amount"] > 0.3:
		phone.show()
	else:
		phone.hide()

func interact():
	Dialogic.VAR.worker_id = worker_identity.worker_id
	Dialogic.start("share_id")
