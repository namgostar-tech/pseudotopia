extends CharacterBody3D

@onready var hands: Node3D = $Hands
@onready var right_hand: AnimatedSprite3D = $Hands/RightHand
@onready var left_hand: AnimatedSprite3D = $Hands/LeftHand
@onready var head: Node3D = $Head
@onready var navigation: NavigationAgent3D = $NavigationAgent3D
@onready var eye_sprite: AnimatedSprite3D = $Head/EyeSprite
@onready var visible_on_screen_notifier_3d: VisibleOnScreenNotifier3D = $VisibleOnScreenNotifier3D
@onready var ticking_sound: AudioStreamPlayer3D = $TickingSound

@export var pursuit_speed_2 : float = 3.0
@export var pursuit_speed_3 : float = 3.0
@export var retreat_speed : float = 1.5
@export_range(-180.0, 180.0, 1.0) var right_hand_spin_degrees: float = 0.0
@export_range(-180.0, 180.0, 1.0) var left_hand_spin_degrees: float = 0.0

@export var eye_texture_array : Texture2DArray

var camera: Camera3D
var player: Player
var initial_position: Vector3

# Timers and intervals for each hand
var right_hand_timer: float = 0.0
var right_hand_interval: float = 0.0
var left_hand_timer: float = 0.0
var left_hand_interval: float = 0.0

@export var aggression : int = 0

func _ready():
	camera = get_viewport().get_camera_3d()
	player = get_tree().current_scene.player
	_init_hands()
	eye_sprite.play()
	initial_position = global_position

func _process(delta: float) -> void:
	if camera:
		_update_hands(delta)
		match aggression:
			3:
				if !visible_on_screen_notifier_3d.is_on_screen():
					walk_to_position(player.global_position, false)
					ticking_sound.stream_paused = false
					if !ticking_sound.playing:
						ticking_sound.play()
				else:
					ticking_sound.stream_paused = true
					walk_to_position(initial_position, true)
				hands.show()
				_face_camera_with_spin(head, 0)
			2:
				hands.show()
				_face_camera_with_spin(head, 0)
			1:
				hands.hide()
				_face_camera_with_spin(head, 0)
			0:
				hands.hide()
				head.rotation_degrees = Vector3(0.0, -180.0, 0.0)

func walk_to_position(target_position : Vector3, snap_at_end : bool, min_distance : float = 0.06, target_rotation : Vector3 = Vector3(0.0, -90.0, 0.0)):
	if global_position.distance_to(target_position) > min_distance or snap_at_end == false:
		var direction = Vector3()
		navigation.target_position = target_position
		direction = navigation.get_next_path_position() - global_position
		direction = direction.normalized()
		velocity = direction * speed
		move_and_slide()
		rotation.y = lerp_angle(rotation.y, atan2(velocity.x,velocity.z), .1)
		return false
	else:
		global_position = target_position
		global_rotation = target_rotation
		return true

func _face_camera_with_spin(node: Node3D, spin_degrees: float) -> void:
	var to_camera = (camera.global_transform.origin - node.global_transform.origin).normalized()
	node.look_at(camera.global_transform.origin, Vector3.UP)

	var spin_radians = deg_to_rad(spin_degrees)
	var spin_basis = Basis(to_camera, spin_radians)
	node.global_transform.basis = spin_basis * node.global_transform.basis

func _init_hands():
	if randf() > 0.5:
		right_hand.frame = 5
	else:
		left_hand.frame = 5
	right_hand.play()
	left_hand.play()
	_reset_right_hand_interval()
	_reset_left_hand_interval()

func _update_hands(delta: float) -> void:
	# Rotate hands
	_face_camera_with_spin(right_hand, right_hand_spin_degrees)
	_face_camera_with_spin(left_hand, left_hand_spin_degrees)

	# Right hand update
	right_hand_timer += delta
	if right_hand_timer >= right_hand_interval:
		right_hand_spin_degrees = randf_range(0.0, 80.0)
		_randomize_hand_visuals(right_hand)
		right_hand_timer = 0.0
		_reset_right_hand_interval()

	# Left hand update
	left_hand_timer += delta
	if left_hand_timer >= left_hand_interval:
		left_hand_spin_degrees = randf_range(-80.0, 0.0)
		_randomize_hand_visuals(left_hand)
		left_hand_timer = 0.0
		_reset_left_hand_interval()

func _randomize_hand_visuals(sprite: AnimatedSprite3D) -> void:
	var s = randf_range(0.8, 1.2)
	sprite.scale = Vector3(s, s, s)
	sprite.offset = Vector2(randf_range(-5.0, 5.0), randf_range(25.0, 35.0))

func _reset_right_hand_interval():
	right_hand_interval = randf_range(0.2, 0.5)

func _reset_left_hand_interval():
	left_hand_interval = randf_range(0.2, 0.5)
