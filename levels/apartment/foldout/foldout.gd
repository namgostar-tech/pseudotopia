class_name Foldout
extends Operable

@onready var audio_stream_player_3d: AudioStreamPlayer3D = $AudioStreamPlayer3D

func _ready() -> void:
	super._ready()
	exited.connect(wake_up_complete)
	exiting.connect(play_get_up_sound)

func wake_up_complete() -> void:
	TaskManager.complete_task("wake_up")

func play_get_up_sound() -> void:
	audio_stream_player_3d.play()
