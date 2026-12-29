@tool
class_name Walk
extends ActionLeaf

@export var detection_range : float = 0.5
@export var target : Node3D
@export var face_player_after : bool = false
@export var wait_time : float = 0.0
@export var work_station : bool = false
var player : Player

var wait_timer : Timer
var ready_to_tick : bool = false
var the_actor

func before_run(actor, blackboard) -> void:
	if Global.level:
		player = Global.level.player
	the_actor = actor
	if work_station:
		target = actor.work_station
	if wait_time != 0:
		wait_timer = Timer.new()
		add_child(wait_timer)
		wait_timer.start(wait_time)
		wait_timer.timeout.connect(start_ticking)
	else:
		ready_to_tick = true
	
func tick(actor, blackboard) -> int:
	if actor.global_position.distance_to(target.global_position) < detection_range:
			return SUCCESS
	if ready_to_tick:
		var delta = get_physics_process_delta_time()
		actor.walk_to(target, delta)
	return RUNNING

func start_ticking() -> void:
	ready_to_tick = true

func after_run(actor, blackboard) -> void:
	if face_player_after:
		actor.face_target(player.CAMERA_CONTROLLER.global_position)
