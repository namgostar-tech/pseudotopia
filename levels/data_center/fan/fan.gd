extends Node3D

@onready var blades: MeshInstance3D = $Fan/Blades

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	blades.rotation_degrees.z += delta * 1000
	if blades.rotation_degrees.z > 360:
		blades.rotation_degrees.z -= 360
