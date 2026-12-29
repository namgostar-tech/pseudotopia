class_name ApplicationContainer
extends Panel

@export var application : PackedScene
@export var default_size : Vector2 = Vector2(320, 220)
@export var default_pos : Vector2 = Vector2(200, 200)
@export var min_size : Vector2 = Vector2(120, 150)
@export var max_size : Vector2 = Vector2(800, 396)

@onready var container: PanelContainer = $Container
@onready var minimize_button: Button = $HBoxContainer/Minimize
@onready var maximize_button: Button = $HBoxContainer/Maximize
@onready var close_button: Button = $HBoxContainer/Close
@onready var label: Label = $Label
@onready var right_grab: Button = $RightGrab
@onready var bottom_grab: Button = $BottomGrab
@onready var corner_grab: Button = $CornerGrab
@onready var top_grab: Button = $TopGrab
@onready var size_label: Label = $Size

var maximized : bool = false
var resizing = RESIZING.NONE
var moving = false
var moving_from = Vector2.ZERO
var previous_pos = min_size
var previous_size = max_size
var can_move : bool = true
var can_resize : bool = true

var desktop_os: DesktopOS

enum RESIZING {RIGHT, BOTTOM, CORNER, NONE}

func _process(delta: float) -> void:
	if !Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		resizing = RESIZING.NONE
		moving = false
		moving_from = Vector2.ZERO
		size_label.hide()
	if moving:
		position = Vector2(get_parent().get_local_mouse_position() - moving_from).clamp(Vector2.ZERO, Vector2(750, 360))
		size_label.text = str(Vector2i(position))
		size_label.show()
	match resizing:
		RESIZING.RIGHT:
			size.x = clamp(get_local_mouse_position().x, min_size.x, max_size.x)
			size_label.text = str(Vector2i(size))
			size_label.show()
		RESIZING.BOTTOM:
			size.y = clamp(get_local_mouse_position().y, min_size.y, max_size.y)
			size_label.text = str(Vector2i(size))
			size_label.show()
		RESIZING.CORNER:
			size = get_local_mouse_position().clamp(min_size, max_size)
			size_label.text = str(Vector2i(size))
			size_label.show()
	if get_viewport().gui_get_focus_owner() and is_ancestor_of(get_viewport().gui_get_focus_owner()):
		move_to_front()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var new_application = application.instantiate()
	if new_application.default_size:
		default_size = new_application.default_size
	if new_application.default_pos:
		default_pos = new_application.default_pos
	if new_application.min_size:
		min_size = new_application.min_size
	if new_application.max_size and new_application.max_size != Vector2.ZERO:
		max_size = new_application.max_size
	if !new_application.can_minimize:
		minimize_button.hide()
	if !new_application.can_maximize:
		maximize_button.hide()
	if !new_application.can_close:
		close_button.hide()
	if !new_application.can_move:
		can_move = false
	if !new_application.can_resize:
		can_resize = false
	size = default_size
	position = default_pos
	new_application.desktop_os = desktop_os
	container.add_child(new_application)
	new_application.container = self
	if new_application.auto_maximize:
		maximize()
	label.text = new_application.name

func minimize() -> void:
	hide()

func maximize() -> void:
	if maximized:
		maximized = false
		size = previous_size
		position = previous_pos
	else:
		previous_size = size
		previous_pos = position
		maximized = true
		size = Vector2(800, 396)
		position = Vector2(0, 0)

func close() -> void:
	if container.get_child(0).persistant:
		minimize()
	else:
		queue_free()

func _on_right_grab_button_down() -> void:
	if can_resize:
		resizing = RESIZING.RIGHT
		maximized = false

func _on_bottom_grab_button_down() -> void:
	if can_resize:
		resizing = RESIZING.BOTTOM
		maximized = false

func _on_corner_grab_button_down() -> void:
	if can_resize:
		resizing = RESIZING.CORNER
		maximized = false

func _on_top_grab_button_down() -> void:
	if can_move:
		moving = true
		if maximized:
			size = previous_size
			maximized = false
			moving_from = top_grab.size / 2.0
		else:
			moving_from = get_local_mouse_position()
