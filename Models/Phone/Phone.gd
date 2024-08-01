class_name Phone
extends Drop

@export var screen_mesh : MeshInstance3D
@export var os : OperatingSystem

func _ready():
	super._ready()
	if PLAYER:
		screen_mesh.material_override.emission_texture.viewport_path = PLAYER.PHONE_VIEWPORT.get_path()
		os = PLAYER.PHONE_VIEWPORT.get_child(0)

func _process(delta):
	if is_instance_valid(os):
		screen_mesh.material_override.emission_energy_multiplier = os.brightness + 0.1
