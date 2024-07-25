class_name Phone
extends Drop

@export var screen_mesh : MeshInstance3D
@export var os : OperatingSystem

func _ready():
	if Global.player:
		screen_mesh.material_override.emission_texture.viewport_path = Global.player.PHONE_VIEWPORT.get_path()
		os = Global.player.PHONE_VIEWPORT.get_child(0)

func _process(delta):
	if os:
		screen_mesh.material_override.emission_energy_multiplier = os.brightness + 0.1
