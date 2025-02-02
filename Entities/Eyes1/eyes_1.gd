extends Node3D

@onready var sprite_3d: Sprite3D = $Sprite3D
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var timer: Timer = $Timer

func _process(delta: float) -> void:
	sprite_3d.flip_h = randf() > 0.5

func _on_timer_timeout() -> void:
	animation_player.play("blink")
	timer.wait_time = randf_range(0.2, 5.0)
