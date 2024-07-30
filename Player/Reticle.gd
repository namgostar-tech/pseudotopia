class_name Reticle
extends CenterContainer

@export_range(1, 15, 0.5) var max_length : float = 7.0
@export_range(1, 7, 0.5) var thickness : float = 4.0
@export_range(0.0, 1.0, 0.05) var max_alpha : float = 0.75
@export_range(0.0, 1.0, 0.05) var min_alpha : float = 0.05

@onready var up : Line2D = $Up
@onready var down : Line2D = $Down
@onready var left : Line2D = $Left
@onready var right : Line2D = $Right

var looking_at : bool = false
var now_turning : bool = false
var done_turning : bool = false
var open : bool = false
var leng : float = 0.0
var target_rot : float = 0.0
var alpha : float = 0.0

func _ready():
	up.width = thickness
	down.width = thickness
	left.width = thickness
	right.width = thickness
	set_ret(0.01, min_alpha)

func _physics_process(delta):
	looking_at = get_tree().current_scene.player.can_interact\
	and is_instance_valid(get_tree().current_scene.player.INTERACTION_RAY.current_collider)\
	and get_tree().current_scene.player.INTERACTION_RAY.current_collider != null\
	and get_tree().current_scene.player.INTERACTION_RAY.current_collider.can_interact
	
	if looking_at != now_turning:
		now_turning = looking_at
		target_rot += 90
		done_turning = false
	
	if !done_turning:
		if looking_at:
			open_reticle(delta)
		else:
			close_reticle(delta)
			
		if abs(rotation_degrees - target_rot) < 2:
			done_turning = true
			rotation_degrees = 0
			target_rot = 0
			if open:
				leng = max_length
				alpha = max_alpha
			else:
				leng = 0.01
				alpha = min_alpha
			set_ret(leng, alpha)

func open_reticle(delta):
	open = true
	alpha = lerpf(alpha, max_alpha, delta * 10)
	leng = lerpf(leng, max_length, delta * 10)
	rotation_degrees = lerpf(rotation_degrees, target_rot, delta * 10)
	set_ret(leng, alpha)

func close_reticle(delta):
	open = false
	alpha = lerpf(alpha, min_alpha, delta * 10)
	leng = lerpf(leng, 0.01, delta * 10)
	rotation_degrees = lerpf(rotation_degrees, target_rot, delta * 10)
	set_ret(leng, alpha)

func set_ret(length, transparency):
	up.points[1].y = -length
	down.points[1].y = length
	left.points[1].x = -length
	right.points[1].x = length
	modulate = Color(1.0, 1.0, 1.0, transparency)
