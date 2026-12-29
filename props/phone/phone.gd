class_name Phone
extends Drop

@export var screen_mesh : MeshInstance3D
@export var os : OperatingSystem
@onready var raytraced_audio_player_3d: RaytracedAudioPlayer3D = $RaytracedAudioPlayer3D
@onready var spot_light_3d: SpotLight3D = $SpotLight3D

func _ready() -> void:
	super._ready()
	if PLAYER:
		screen_mesh.material_override.emission_texture.viewport_path = PLAYER.PHONE_VIEWPORT.get_path()
		os = PLAYER.PHONE_VIEWPORT.get_child(0)

func _process(delta) -> void:
	if is_instance_valid(os):
		screen_mesh.material_override.emission_energy_multiplier = os.brightness + 0.1
		raytraced_audio_player_3d.stream_paused = !os.app_in_use or os.app_in_use.name != "Sloppr"
		if os.app_in_use and os.app_in_use.name == "Flashlight":
			spot_light_3d.show()
		else:
			spot_light_3d.hide()
