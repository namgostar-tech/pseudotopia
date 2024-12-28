extends Node3D

@export var range : float = 15.0
@export var max_bright : float = 5.0
@export var min_bright : float = 0.0
@onready var omni_light_3d: OmniLight3D = $OmniLight3D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.
	
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	var player_distance = get_tree().current_scene.player.global_position.distance_to(global_position)
	var target_light_energy = remap(player_distance, 0, range, max_bright, min_bright)
	omni_light_3d.light_energy = target_light_energy + randf_range(-0.1, 0.1)
	if target_light_energy < 1.0:
		omni_light_3d.hide()
	else:
		omni_light_3d.show()
