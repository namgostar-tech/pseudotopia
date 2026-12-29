class_name Puddle
extends Interactable

@onready var sprite_3d: AnimatedSprite3D = $Sprite3D
@onready var collision_shape_3d: CollisionShape3D = $CollisionShape3D
@onready var little_splash: GPUParticles3D = $LittleSplash
@onready var medium_splash: GPUParticles3D = $MediumSplash
@onready var big_splash: GPUParticles3D = $BigSplash
@onready var sound: AudioStreamPlayer3D = $Sound

@export var current_floor : int = 0

func _ready() -> void:
	super._ready()
	sprite_3d.play("default")
	current_scene = Global.level
	if current_scene is DataCenter and current_scene.server_room.player_on_floor:
		current_floor = current_scene.server_room.current_floor

func interact() -> void:
	super.interact()
	if PLAYER.HAND.get_child_count() > 0 and PLAYER.HAND.get_child(0) is Mop:
		can_interact = false
		little_splash.emitting = true
		medium_splash.emitting = true
		big_splash.emitting = true
		sound.play()
		var tween = get_tree().create_tween()
		tween.tween_property(sprite_3d, "modulate:a", 0.0, 0.5)
		await tween.finished
		queue_free()

func _process(delta) -> void:
	if current_scene and current_scene is DataCenter and get_parent() is not ItemHolder:
		if current_scene.server_room.current_floor == current_floor or current_floor == 0:
			show()
			collision_shape_3d.disabled = false
		else:
			hide()
			collision_shape_3d.disabled = true
