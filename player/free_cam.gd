class_name FreeCam
extends Control

@onready var camera: Camera3D = $SubViewportContainer/SubViewport/Camera3D
@onready var sub: SubViewportContainer = $SubViewportContainer

@export var speed : float = 25

enum state {CLOSED, MINIMIZED, MAXIMIZED}

var current_state = state.CLOSED

func _ready() -> void:
	change_to_state(state.CLOSED)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta: float) -> void:
	var input_vector_2 : Vector2 = Input.get_vector("free_cam_left", "free_cam_right", "free_cam_forward", "free_cam_backward")
	var up_down : float = int(Input.is_action_pressed("free_cam_up")) - int(Input.is_action_pressed("free_cam_down"))
	var input_vector_3 : Vector3 = Vector3(input_vector_2.x, 0, input_vector_2.y) * 0.01 * speed
	
	camera.global_position += input_vector_3.rotated(Vector3.UP, camera.rotation.y)
	camera.global_position.y += up_down * 0.08
	
	var input_vector_cam : Vector2 = Input.get_vector("ui_down", "ui_up", "ui_right", "ui_left")
	
	camera.rotation_degrees += Vector3(input_vector_cam.x, input_vector_cam.y, 0)
	
	if Input.is_action_just_pressed("free_cam_toggle"):
		match current_state:
			state.CLOSED:
				change_to_state(state.MINIMIZED)
			state.MINIMIZED:
				change_to_state(state.MAXIMIZED)
			state.MAXIMIZED:
				change_to_state(state.CLOSED)
	
	if Input.is_action_just_pressed("ui_home") and Global.level and Global.level.player:
		Global.level.player.global_position = camera.global_position

func  _process(delta: float) -> void:
	size = DisplayServer.screen_get_size()
	position = Vector2.ZERO

func change_to_state(new_state) -> void:
	current_state = new_state
	match new_state:
		state.CLOSED:
			sub.hide()
			sub.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
			sub.size = Vector2(300, 300)
		state.MINIMIZED:
			sub.show()
			sub.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
			sub.size = Vector2(300, 300)
		state.MAXIMIZED:
			sub.show()
			sub.set_anchors_preset(Control.PRESET_FULL_RECT)
			sub.size = DisplayServer.screen_get_size()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		if current_state == state.MAXIMIZED:
			camera.rotation.x += (-event.relative.y) / 300
			camera.rotation.y += (-event.relative.x) / 300
		camera.rotation.x = clampf(camera.rotation.x, deg_to_rad(-90.0), deg_to_rad(90.0))
