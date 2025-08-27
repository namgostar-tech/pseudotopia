extends Operable

@onready var animation_player: AnimationPlayer = $"../AnimationPlayer"
@onready var animation_tree: AnimationTree = $"../AnimationTree"
@onready var floppy_disk: MeshInstance3D = $"../metarig/Skeleton3D/BoneAttachment3D/FloppyDisk"

@export var floppy_disk_item : Item

var animation_sitting_talking : int = -1
var been_through_the_dialogue : bool

func _ready():
	super._ready()
	animation_player.play("sitting_idle")
	Dialogic.timeline_ended.connect(on_timeline_ended)
	Dialogic.timeline_started.connect(on_timeline_started)
	Dialogic.Text.textbox_updated.connect(textbox_updated)
	Dialogic.signal_event.connect(_on_dialogue)

func textbox_updated():
	animation_sitting_talking = randi_range(-1,1)
	if animation_sitting_talking == -1 and randi() % 3 == 0:
		animation_tree["parameters/sip/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE

func _physics_process(delta: float) -> void:
	animation_tree["parameters/talking/blend_amount"] = lerpf(animation_tree["parameters/talking/blend_amount"], animation_sitting_talking, delta * 5)

func interact():
	super.interact()
	TaskManager.complete_task("find_logan")
	if operating:
		if Global.night == true:
			if been_through_the_dialogue:
				if Global.day == Global.DAYS.THURSDAY:
					Dialogic.start("thursday_questions")
				else:
					Dialogic.start("see_you_tomorrow")
			else:
				match Global.day:
					Global.DAYS.MONDAY:
						Dialogic.start("monday_rant")
					Global.DAYS.TUESDAY:
						Dialogic.start("tuesday_rant")
					Global.DAYS.WEDNESDAY:
						Dialogic.start("wednesday_rant")
					Global.DAYS.THURSDAY:
						Dialogic.start("thursday_rant")
	else:
		if Global.night == false:
			match Global.day:
				Global.DAYS.MONDAY:
					Dialogic.start("monday_crapshoot")
				Global.DAYS.TUESDAY:
					Dialogic.start("tuesday_crapshoot")
				Global.DAYS.WEDNESDAY:
					Dialogic.start("wednesday_crapshoot")
				Global.DAYS.THURSDAY:
					Dialogic.start("thursday_crapshoot")

func on_timeline_ended():
	animation_sitting_talking = -1
	if PLAYER.STATE_MACHINE.CURRENT_STATE is OperatingPlayerState:
		PLAYER.STATE_MACHINE.CURRENT_STATE.begin_exit()
		if !been_through_the_dialogue:
			been_through_the_dialogue = true
			TaskManager.create_task_instance("go_to_apartments")

func _on_dialogue(arg : String):
	await get_tree().create_timer(0.3).timeout
	if arg == "give_disk":
		animation_tree["parameters/sip/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_ABORT
		animation_sitting_talking = 1
		floppy_disk.show()
	elif arg == "unhand_disk":
		floppy_disk.hide()
		if PLAYER.INVENTORY_INTERFACE.is_inventory_full():
			PLAYER.INVENTORY_INTERFACE.drop_first_or_second_if_first_is_phone()
		PLAYER.INVENTORY_INTERFACE.give(floppy_disk_item, 1)
		animation_tree["parameters/sip/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE

func on_timeline_started():
	await get_tree().create_timer(0.1).timeout
	if PLAYER.STATE_MACHINE.CURRENT_STATE is OperatingPlayerState:
		animation_sitting_talking = 1
	else:
		animation_sitting_talking = 0
