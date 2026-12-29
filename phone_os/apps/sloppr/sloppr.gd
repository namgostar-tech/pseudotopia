extends App

@onready var slop: AnimatedSprite2D = $Slop
@onready var next_slop: Sprite2D = $NextSlop
@onready var handle: Label = $Slop/Handle
@onready var thumbs_up: Button = $ThumbsUp
@onready var thumbs_down: Button = $ThumbsDown
@onready var foreground: ColorRect = $Foreground
@onready var panel: PanelContainer = $Panel
@onready var title: Label = $Panel/VBoxContainer/Title
@onready var body: Label = $Panel/VBoxContainer/Body
@onready var blur: Panel = $Blur

@export var is_desktop_edition : bool = false

const DEFAULT_HANDLES := preload("res://phone_os/apps/sloppr/sloppr_handles.tres")
var handles_resource: SlopprHandles = DEFAULT_HANDLES

var useable : bool = true

var preference_dict : Dictionary = {
	"sports" : 0.0,
	"food" : 0.0,
	"fashion" : 0.0,
	"nature" : 0.0,
	"fitness" : 0.0,
	"tech" : 0.0,
	"art" : 0.0,
	"travel" : 0.0,
	"memes" : 0.0,
	"beauty" : 0.0,
	"animals" : 0.0,
	"decor" : 0.0,
}

var slop_resting_position : Vector2
var next_slop_resting_position : Vector2
var mouse_over : Control
var disabled : bool = false

func _ready() -> void:
	super._ready()
	initialize_handle_arrays()
	load_new_slop(preference_dict.keys().pick_random())
	slop_resting_position = slop.position
	next_slop_resting_position = next_slop.position
	thumbs_up.mouse_entered.connect(thumbs_up_mouse_entered)
	thumbs_up.mouse_exited.connect(thumbs_up_mouse_exited)
	thumbs_down.mouse_entered.connect(thumbs_down_mouse_entered)
	thumbs_down.mouse_exited.connect(thumbs_down_mouse_exited)
	foreground.mouse_entered.connect(foreground_mouse_entered)
	foreground.mouse_exited.connect(foreground_mouse_exited)
	
func _process(delta) -> void:
	super._process(delta)
	var first_incomplete_task = TaskManager.get_first_incomplete_task()
	var data_center := Global.level as DataCenter
	if data_center and first_incomplete_task and first_incomplete_task is Dictionary:
		if data_center.clocked_in and first_incomplete_task["name"] != "Wait for Further Instruction":
			panel.show()
			TaskPresenter.apply_to_labels(first_incomplete_task, title, body)
		else:
			panel.hide()
	else:
		panel.hide()
	blur.visible = panel.visible
	if Input.is_action_just_pressed("ui_accept") and (player.phone_in_hand or is_desktop_edition) and !panel.visible:
		if mouse_over == thumbs_up and !disabled:
			preference_dict[slop.animation] += 5.0
			thumbs_up.scale = Vector2.ONE * 0.7
		elif mouse_over == thumbs_down and !disabled:
			preference_dict[slop.animation] -= 5.0
			thumbs_down.scale = Vector2.ONE * 0.7
		elif (mouse_over == foreground or !is_desktop_edition) and !disabled:
			scroll_slop()
	if mouse_over == thumbs_up:
		thumbs_up.scale = lerp(thumbs_up.scale, Vector2.ONE * 1.2, delta * 15)
		thumbs_down.scale = lerp(thumbs_down.scale, Vector2.ONE * 0.8, delta * 15)
	elif mouse_over == thumbs_down:
		thumbs_up.scale = lerp(thumbs_up.scale, Vector2.ONE * 0.8, delta * 15)
		thumbs_down.scale = lerp(thumbs_down.scale, Vector2.ONE * 1.2, delta * 15)
	else:
		thumbs_up.scale = lerp(thumbs_up.scale, Vector2.ONE * 1.0, delta * 15)
		thumbs_down.scale = lerp(thumbs_down.scale, Vector2.ONE * 1.0, delta * 15)

func _physics_process(delta: float) -> void:
	preference_dict[slop.animation] += 0.1

func thumbs_up_mouse_entered() -> void:
	mouse_over = thumbs_up

func thumbs_up_mouse_exited() -> void:
	mouse_over = null

func thumbs_down_mouse_entered() -> void:
	mouse_over = thumbs_down

func thumbs_down_mouse_exited() -> void:
	mouse_over = null

func foreground_mouse_entered() -> void:
	mouse_over = foreground
	
func foreground_mouse_exited() -> void:
	mouse_over = null

func scroll_slop() -> void:
	var tween1 = get_tree().create_tween()
	tween1.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	# Start next_slop movement immediately (independent tween)
	tween1.tween_property(next_slop, "position:y", slop_resting_position.y, 0.2)
	tween1.parallel().tween_property(next_slop, "scale", slop.scale, 0.2)
	tween1.parallel().tween_property(next_slop, "modulate", Color(0.0, 0.0, 0.0, 0.0), 0.2)

	var tween2 = get_tree().create_tween()
	tween2.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)

	# Slop moves up slightly and fades out in parallel
	tween2.parallel().tween_property(slop, "position:y", slop_resting_position.y - 5.0, 0.1)
	tween2.parallel().tween_property(slop, "modulate", Color(0, 0, 0, 0), 0.1)

	# After fade out, teleport slop to next_slop's position
	tween2.tween_callback(Callable(slop, "set_modulate").bind(Color(0, 0, 0, 0)))
	tween2.tween_callback(Callable(slop, "set_position").bind(next_slop.position - Vector2(0.0, 3.0)))
	tween2.tween_callback(Callable(slop, "set_scale").bind(next_slop.scale))
	tween2.tween_callback(Callable(self, "load_new_slop").bind(get_weighted_random_preference()))
	tween2.tween_callback(Callable(player, "add_anxiety").bind(-0.01))

	# Animate slop back and fade in
	tween2.tween_property(slop, "position:y", slop_resting_position.y, 0.1)
	tween2.parallel().tween_property(slop, "scale", Vector2(0.667, 0.667), 0.1)
	tween2.parallel().tween_property(slop, "modulate", Color(1, 1, 1, 1), 0.1)

	# Instantly hide next_slop and teleport it
	tween2.tween_callback(Callable(next_slop, "set_modulate").bind(Color(0, 0, 0, 0)))
	tween2.tween_callback(Callable(next_slop, "set_scale").bind(Vector2(0.629, 0.629)))
	tween2.tween_callback(Callable(next_slop, "set_position").bind(next_slop_resting_position))

	# Fade next_slop back in
	tween2.tween_property(next_slop, "modulate", Color(1, 1, 1, 1), 0.1)
	
func get_weighted_random_preference() -> String:
	var keys = preference_dict.keys()
	if keys.size() == 0:
		return ""  # return empty if dictionary is empty
	
	# Sort keys by their values (highest first)
	var sorted_keys = keys.duplicate()
	sorted_keys.sort_custom(func(a, b): return preference_dict[b] < preference_dict[a])

	var highest = sorted_keys[0]
	var second_highest = ""
	if sorted_keys.size() > 1:
		second_highest = sorted_keys[1]
	
	var other_keys = []
	for i in range(2, sorted_keys.size()):
		other_keys.append(sorted_keys[i])
	
	var rand = randf()
	if rand < 0.4:
		return highest
	elif rand < 0.6 and second_highest != "":
		return second_highest
	else:
		# Randomly select from the remaining keys
		if other_keys.size() == 0:
			# Only one or two keys exist
			return highest if second_highest == "" else second_highest
		else:
			return other_keys[randi() % other_keys.size()]

func load_new_slop(category : String) -> void:
	pick_random_name_from_category(category)
	slop.animation = category
	slop.set_frame_and_progress(randi_range(0, 63), 0.0)

func pick_random_name_from_category(category : String) -> void:
	var list: PackedStringArray = handles_resource.get_handles(category)
	var selection: String = list[randi() % list.size()] if list.size() > 0 else "null"
	handle.text = "@" + selection

func initialize_handle_arrays() -> void:
	if handles_resource == null:
		handles_resource = DEFAULT_HANDLES
