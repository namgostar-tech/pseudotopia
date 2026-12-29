class_name Toilet
extends Interactable

var lid_open : bool = false

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var full: AnimatedSprite3D = $Full
@onready var half: AnimatedSprite3D = $Half
@onready var quarter: AnimatedSprite3D = $Quarter
@onready var empty: Sprite3D = $Empty
@onready var timeout: Timer = $Timeout
@onready var stink_lines: GPUParticles3D = $StinkLines
@onready var little_splash: GPUParticles3D = $LittleSplash
@onready var medium_splash: GPUParticles3D = $MediumSplash
@onready var big_splash: GPUParticles3D = $BigSplash
@onready var toilet_open: AudioStreamPlayer3D = $ToiletOpen
@onready var toilet_close: AudioStreamPlayer3D = $ToiletClose
@onready var plunge_sound: AudioStreamPlayer3D = $Plunge
@onready var toilet_flush: AudioStreamPlayer3D = $ToiletFlush

@export var clog_level : int = 0

func _ready() -> void:
	super._ready()
	update_liquid_level()
	timeout.timeout.connect(plunge)

func interact() -> void:
	super.interact()
	if lid_open:
		if PLAYER.HAND.get_child_count() > 0 and PLAYER.HAND.get_child(0) is Plunger and clog_level > 0:
			if timeout.is_stopped():
				timeout.start()
		else:
			close_lid()
	else:
		open_lid()

func close_lid() -> void:
	animation_player.play("close_lid")
	lid_open = false
	update_liquid_level()
	toilet_close.play()

func open_lid() -> void:
	animation_player.play("open_lid")
	lid_open = true
	update_liquid_level()
	toilet_open.play()

func plunge() -> void:
	clog_level = clampi(clog_level - 1, 0, 3)
	little_splash.emitting = true
	medium_splash.emitting = true
	big_splash.emitting = true
	if clog_level == 0:
		TaskManager.complete_task("plunge_toilet")
		toilet_flush.play()
	update_liquid_level()
	plunge_sound.play()

func clog_toilet() -> void:
	clog_level = 3
	lid_open = false
	update_liquid_level()
	TaskManager.create_task_instance("plunge_toilet")

func update_liquid_level() -> void:
	match clog_level:
		3:
			full.show()
			half.hide()
			quarter.hide()
			empty.hide()
			full.play("Full")
			half.stop()
			quarter.stop()
			stink_lines.emitting = lid_open
			stink_lines.amount = 6
		2:
			full.hide()
			half.show()
			quarter.hide()
			empty.hide()
			full.stop()
			half.play("Half")
			quarter.stop()
			stink_lines.emitting = lid_open
			stink_lines.amount = 4
		1:
			full.hide()
			half.hide()
			quarter.show()
			empty.hide()
			full.stop()
			half.stop()
			quarter.play("Quarter")
			stink_lines.emitting = lid_open
			stink_lines.amount = 2
		0:
			full.hide()
			half.hide()
			quarter.hide()
			empty.show()
			full.stop()
			half.stop()
			quarter.stop()
			stink_lines.emitting = false
			stink_lines.amount = 1
