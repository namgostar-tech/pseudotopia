extends Node3D

@onready var lightcone: MeshInstance3D = $Lightcone
@onready var spot_light_3d: SpotLight3D = $SpotLight3D

@export var enabled : bool = true

func _ready() -> void:
	spot_light_3d.visible = enabled
	lightcone.visible = enabled
