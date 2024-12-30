extends MeshInstance3D

@onready var omni_light_3d: OmniLight3D = $OmniLight3D

@export var flicker_strength: float = 0.3

var starting_energy : float = 0.0

func _ready() -> void:
	starting_energy = omni_light_3d.light_energy

func _process(delta: float) -> void:
	omni_light_3d.light_energy = starting_energy + (randf_range(-1.0, 1.0) * flicker_strength)
