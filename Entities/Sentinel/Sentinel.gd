extends CharacterBody3D

@onready var hands: Node3D = $Hands
@onready var right_hand: AnimatedSprite3D = $Hands/RightHand
@onready var left_hand: AnimatedSprite3D = $Hands/LeftHand
@onready var head: Node3D = $Head
@onready var navigation: NavigationAgent3D = $NavigationAgent3D
@onready var eye_sprite: AnimatedSprite3D = $Head/EyeSprite
@onready var visible_on_screen_notifier_3d: VisibleOnScreenNotifier3D = $VisibleOnScreenNotifier3D
@onready var ticking_sound: AudioStreamPlayer3D = $TickingSound
@onready var right_wheel: MeshInstance3D = $Wheels/RightWheel
@onready var left_wheel: MeshInstance3D = $Wheels/LeftWheel
@onready var gpu_particles_3d: GPUParticles3D = $GPUParticles3D
@onready var screen: Sprite3D = $Screen
@onready var jumpscare_reference: Node3D = $JumpscareReference

@export var screen_off : bool = false
@export var pursuit_speed_2_min : float = 1.5
@export var pursuit_speed_2_max : float = 1.5
@export var pursuit_speed_3 : float = 2.5
@export var retreat_speed : float = 1.2
@export_range(-180.0, 180.0, 1.0) var right_hand_spin_degrees: float = 0.0
@export_range(-180.0, 180.0, 1.0) var left_hand_spin_degrees: float = 0.0
@export var aggression_0_screen_texture : Texture2D
@export var aggression_1_screen_texture : Texture2D
@export var aggression_2_screen_texture : Texture2D
@export var aggression_3_screen_texture : Texture2D
@export var aggression_0_glow_color : Color = Color.WHITE
@export var aggression_1_glow_color : Color = Color.WHITE
@export var aggression_2_glow_color : Color = Color.WHITE
@export var aggression_3_glow_color : Color = Color.WHITE
@export var server_room : ServerRoom

@onready var glow: Sprite3D = $Glow
@onready var glow_2: Sprite3D = $Glow2

var camera: Camera3D
var player: Player
var initial_position: Vector3
var initial_rotation: Vector3 = Vector3(0.0, 0.0, 0.0)
var pursuing_employee : Worker

# Timers and intervals for each hand
var right_hand_timer: float = 0.0
var right_hand_interval: float = 0.0
var left_hand_timer: float = 0.0
var left_hand_interval: float = 0.0
var previous_y_rotation: float = 0.0
var previous_position: Vector3

@export var aggression : int = 0

const WHEEL_RADIUS := 0.225
const WHEEL_CIRCUMFERENCE := PI * WHEEL_RADIUS * 2  # ≈ 1.41372

func _ready():
	camera = get_viewport().get_camera_3d()
	player = get_tree().current_scene.player
	_init_hands()
	eye_sprite.play()
	initial_position = global_position
	initial_rotation = global_rotation_degrees
	previous_position = initial_position
	previous_y_rotation = rotation.y

func _physics_process(delta: float) -> void:
	# ANGULAR Y ROTATION
	var current_y_rotation = rotation.y
	var delta_y_rotation = wrapf(current_y_rotation - previous_y_rotation, -PI, PI)
	var angular_velocity_y = delta_y_rotation / delta

	# FORWARD LINEAR SPEED
	var displacement = global_position - previous_position
	var forward_dir = transform.basis.z.normalized()  # Local +Z is forward in Godot
	var forward_speed = -displacement.dot(forward_dir) / delta  # Negate so +speed = forward

	_update_wheel_spin(delta, forward_speed, angular_velocity_y)
	
	# Update tracking vars
	previous_y_rotation = current_y_rotation
	previous_position = global_position
	
	gpu_particles_3d.draw_pass_1.material.set_shader_parameter("distance_fade", global_position.distance_to(player.global_position))

	screen.visible = !screen_off
	glow.visible = screen.visible
	glow_2.visible = screen.visible

	if server_room and !server_room.player_on_floor:
		aggression = 0
		hide()
	elif player.anxiety >= 0.85:
		aggression = 3
		show()
	elif player.anxiety >= 0.5:
		aggression = 2
		show()
	elif player.anxiety >= 0.2:
		aggression = 1
		show()
	else:
		aggression = 0
		show()
	
	if player.current_state == player.JUMPSCARE and global_position.distance_to(player.global_position) < 0.8:
		player.jumpscare(jumpscare_reference.global_position, jumpscare_reference.global_rotation_degrees, delta)
		
	if camera and visible and !pursuing_employee:
		_update_hands(delta)
		match aggression:
			3:
				if !visible_on_screen_notifier_3d.is_on_screen():
					walk_to_position(player.global_position, false, pursuit_speed_3)
					ticking_sound.stream_paused = false
					if !ticking_sound.playing:
						ticking_sound.play()
					if global_position.distance_to(player.global_position) < 0.6:
						player.jumpscare(jumpscare_reference.global_position, jumpscare_reference.global_rotation_degrees, delta)
				else:
					ticking_sound.stream_paused = true
				hands.show()
				eye_sprite.show()
				gpu_particles_3d.show()
				if aggression_3_screen_texture:
					screen.texture = aggression_3_screen_texture
				glow.material_override.albedo_color = aggression_3_glow_color
				_face_camera_with_spin(head, 0)
			2:
				if !visible_on_screen_notifier_3d.is_on_screen():
					walk_to_position(player.global_position, false, remap(player.anxiety, 0.5, 0.85, pursuit_speed_2_min, pursuit_speed_2_max))
					ticking_sound.stream_paused = false
					if !ticking_sound.playing:
						ticking_sound.play()
				else:
					ticking_sound.stream_paused = true
					walk_to_position(initial_position, true, retreat_speed, true)
				hands.hide()
				eye_sprite.show()
				gpu_particles_3d.show()
				if aggression_2_screen_texture:
					screen.texture = aggression_2_screen_texture
				glow.material_override.albedo_color = aggression_2_glow_color
				_face_camera_with_spin(head, 0)
			1:
				hands.hide()
				eye_sprite.hide()
				gpu_particles_3d.show()
				if aggression_1_screen_texture:
					screen.texture = aggression_1_screen_texture
				glow.material_override.albedo_color = aggression_1_glow_color
				_face_camera_with_spin(head, 0)
				walk_to_position(initial_position, true, retreat_speed, true)
				ticking_sound.stream_paused = true
			0:
				hands.hide()
				eye_sprite.hide()
				gpu_particles_3d.hide()
				head.rotation_degrees = Vector3(0.0, -180.0, 0.0)
				if aggression_0_screen_texture:
					screen.texture = aggression_0_screen_texture
				glow.material_override.albedo_color = aggression_0_glow_color
				walk_to_position(initial_position, true, retreat_speed, true)
				ticking_sound.stream_paused = true
	elif pursuing_employee:
		if server_room.current_floor == pursuing_employee.worker_identity.stationed:
			show()
		else:
			hide()
		head.rotation_degrees = Vector3(0.0, -180.0, 0.0)
		screen.texture = aggression_3_screen_texture
		glow.material_override.albedo_color = aggression_3_glow_color
		walk_to_position(pursuing_employee.global_position, true, pursuit_speed_3, false)
		if global_position.distance_to(pursuing_employee.global_position) < 1.0:
			pursuing_employee.global_position. y -= 100
			pursuing_employee.worker_identity.status = 1
			get_tree().current_scene.worker_terminated.emit(pursuing_employee.worker_identity)
			pursuing_employee = null
			global_position = initial_position
			global_rotation_degrees = initial_rotation

func walk_to_position(target_position : Vector3, snap_at_end : bool, speed : float = 3, walk_backwards : bool = false, min_distance : float = 0.06, target_rotation : Vector3 = initial_rotation):
	if global_position.distance_to(target_position) > min_distance or snap_at_end == false:
		var direction = Vector3()
		navigation.target_position = target_position
		direction = navigation.get_next_path_position() - global_position
		direction = direction.normalized()
		velocity = direction * speed
		move_and_slide()
		if walk_backwards:
			rotation.y = lerp_angle(rotation.y, atan2(velocity.x,velocity.z) + (PI), .1)
		else:
			rotation.y = lerp_angle(rotation.y, atan2(velocity.x,velocity.z), .1)
		return false
	else:
		global_position = global_position.move_toward(target_position, get_physics_process_delta_time() * speed)
		global_rotation_degrees = global_rotation_degrees.move_toward(target_rotation, get_physics_process_delta_time() * 180)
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

func _update_wheel_spin(delta: float, forward_speed: float, angular_velocity_y: float) -> void:
	var axle_width = 0.5  # meters between wheels

	var wheel_spin_from_linear = (forward_speed / WHEEL_CIRCUMFERENCE) * TAU
	var wheel_spin_from_rotation = (angular_velocity_y * axle_width / 2.0) / WHEEL_CIRCUMFERENCE * TAU

	var right_wheel_spin = (-wheel_spin_from_linear + wheel_spin_from_rotation) * delta
	var left_wheel_spin  = (-wheel_spin_from_linear - wheel_spin_from_rotation) * delta

	right_wheel.rotate_x(right_wheel_spin)
	left_wheel.rotate_x(left_wheel_spin)
