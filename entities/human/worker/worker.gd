class_name Worker
extends Entity

enum STATE {WALKING_TO_CHECK_IN,
	WAITING_TO_CHECK_IN,
	WALKING_TO_ELEVATOR,
	LEAVING}

var state = STATE.WALKING_TO_CHECK_IN

var phone : Node3D

@onready var placeholder: Node3D = $Placeholder
@onready var id_bubble: Sprite3D = $IDBubble
@onready var id_label: Label3D = $IDBubble/IDLabel

@export var worker_identity : WorkerIdentity
@export var server_room : ServerRoom
@export var worker_model_scene : PackedScene
@export var work_stations : Node3D

var work_station : Node3D
var will_be_slopping : bool = false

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
		id_label.text = str(worker_identity.worker_id)
	pick_random_work_station()
	await get_tree().create_timer(5.0).timeout
	var data_center := Global.level as DataCenter
	if data_center and data_center.order_of_elimination.size() > 0:
		will_be_slopping = data_center.order_of_elimination.pop_front()
	else:
		will_be_slopping = true

func pick_random_work_station() -> void:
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

func work(delta) -> void:
	super.work(delta)
	global_position = work_station.global_position - Vector3(0.0, 0.225, 0.0)

func slop(delta) -> void:
	super.slop(delta)
	global_position = work_station.global_position - Vector3(0.0, 0.225, 0.0)

func is_work_station_in_view() -> bool:
	return work_station and work_station.get_parent().name == "ServerWorkStationsInView"

func _process(delta: float) -> void:
	var data_center := Global.level as DataCenter
	if (data_center and !data_center.clocked_in) or (worker_identity and worker_identity.on_station_floor and server_room.current_floor != worker_identity.stationed):
		hide()
		COLLISION_SHAPE_3D.disabled = true
	else:
		show()
		COLLISION_SHAPE_3D.disabled = false
	if animation_tree["parameters/slopping/add_amount"] > 0.3:
		phone.show()
	else:
		phone.hide()
		
func _physics_process(delta: float) -> void:
	if worker_identity.clocked_in:
		id_bubble.scale = lerp(id_bubble.scale, Vector3.ONE * 0.5, delta * 8)
		id_bubble.modulate = lerp(id_bubble.modulate, Color(1.0, 1.0, 1.0, 0.0), delta * 10)
		if id_bubble.modulate.a < 0.1:
			id_bubble.hide()
	elif state == STATE.WAITING_TO_CHECK_IN and !id_bubble.visible and !worker_identity.clocked_in:
		show_bubble()
		
func show_bubble() -> void:
	id_bubble.modulate = Color(1.0, 1.0, 1.0, 0.0)
	id_bubble.scale = Vector3.ONE * 0.5
	id_bubble.show()
	var tween = get_tree().create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK).set_parallel(true)
	tween.tween_property(id_bubble, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.3)
	tween.tween_property(id_bubble, "scale", Vector3.ONE, 0.5)

func interact() -> void:
	Dialogic.VAR.worker_id = worker_identity.worker_id
	Dialogic.start("share_id")
