extends Node3D

@export var range : float = 15.0
@export var max_bright : float = 5.0
@export var min_bright : float = 0.0
@onready var omni_light_3d: OmniLight3D = $OmniLight3D

var area : Area3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	disable_light()
	var parent = get_parent()
	if parent is Area3D:
		area = parent
		area.body_entered.connect(enable_light)
		area.body_exited.connect(disable_light)
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if !area:
		proximity_light()

func proximity_light():
	var player_distance = get_tree().current_scene.player.global_position.distance_to(global_position)
	var target_light_energy = clamp(remap(player_distance, 0, range, max_bright, min_bright), min_bright, max_bright)
	omni_light_3d.light_energy = target_light_energy + randf_range(-0.1, 0.1)
	if target_light_energy < 1.0:
		disable_light()
	else:
		enable_light()

func enable_light(body = null):
	if body and body is Player:
		omni_light_3d.show()

func disable_light(body = null):
	if body and body is Player:
		omni_light_3d.hide()
