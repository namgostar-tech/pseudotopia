class_name PlayerMovementState
extends State

@export var CALORIES_COST : float

var PLAYER: Player
var ANIMATION_PLAYER: AnimationPlayer
var ANIMATION_TREE: AnimationTree

func _ready() -> void:
	await owner.ready
	PLAYER = owner as Player
	ANIMATION_PLAYER = PLAYER.ANIMATION_PLAYER
	#ANIMATION_TREE = PLAYER.ANIMATION_TREE

func _process(delta: float) -> void:
	pass

func set_animation_speed(speed, spd, top_spd) -> void:
	var alpha = remap(spd, 0.0, speed, 0.0, 1.0)
	#ANIMATION_TREE["parameters/TimeScale/scale"] = lerp(0.0, top_spd, alpha)
