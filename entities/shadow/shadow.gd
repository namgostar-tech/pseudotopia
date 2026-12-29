class_name Shadow
extends Node3D

@onready var visible_on_screen_notifier_3d: VisibleOnScreenNotifier3D = $VisibleOnScreenNotifier3D
@onready var animated_sprite_3d: AnimatedSprite3D = $AnimatedSprite3D

var rand_chance : float = 0.0

func _ready() -> void:
	animated_sprite_3d.modulate.a = 0.0
	visible_on_screen_notifier_3d.screen_entered.connect(walk_back)
	animated_sprite_3d.stop()
	animated_sprite_3d.animation_finished.connect(hide_away)
	match Global.day:
		Global.DAYS.MONDAY:
			rand_chance = 0.000
		Global.DAYS.TUESDAY:
			rand_chance = 0.001
		Global.DAYS.WEDNESDAY:
			rand_chance = 0.003
		Global.DAYS.THURSDAY:
			rand_chance = 0.006
		Global.DAYS.FRIDAY:
			rand_chance = 0.01

func walk_back() -> void:
	if not (Global.level and Global.level.player):
		return
	var player := Global.level.player
	var distance = global_position.distance_to(player.global_position)
	animated_sprite_3d.flip_h = randf() < 0.5
	if randf() < rand_chance and distance > 3:
		player.add_anxiety(clamp(remap(distance, 3, 12, 0.3, 0.0), 0.0, 0.3))
		animated_sprite_3d.modulate.a = 1.0
		animated_sprite_3d.play()

func hide_away() -> void:
	animated_sprite_3d.modulate.a = 0.0
