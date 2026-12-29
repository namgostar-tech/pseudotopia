extends CharacterBody3D

@onready var hands: Node3D = $Hands
@onready var right_hand: AnimatedSprite3D = $Hands/RightHand
@onready var left_hand: AnimatedSprite3D = $Hands/LeftHand
@onready var head: Node3D = $Head
@onready var navigation: NavigationAgent3D = $NavigationAgent3D
@onready var eye_sprite: AnimatedSprite3D = $Head/EyeSprite
@onready var visible_on_screen_notifier_3d: VisibleOnScreenNotifier3D = $VisibleOnScreenNotifier3D
@onready var right_wheel: MeshInstance3D = $Wheels/RightWheel
@onready var left_wheel: MeshInstance3D = $Wheels/LeftWheel
@onready var gpu_particles_3d: GPUParticles3D = $GPUParticles3D
@onready var screen: Sprite3D = $Screen
@onready var jumpscare_reference: Node3D = $JumpscareReference
@onready var glow: Sprite3D = $Glow
@onready var glow_2: Sprite3D = $Glow2
@onready var ray_cast_3d: RayCast3D = $RayCast3D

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

var camera: Camera3D
var player: Player
var initial_position: Vector3
var initial_rotation: Vector3 = Vector3(0.0, 0.0, 0.0)

var pursuing_employee : Worker
var can_see : bool

var right_hand_timer: float = 0.0
var right_hand_interval: float = 0.0
var left_hand_timer: float = 0.0
var left_hand_interval: float = 0.0

var previous_y_rotation: float = 0.0
var previous_position: Vector3

@export var aggression : int = 0

const WHEEL_RADIUS := 0.225
const WHEEL_CIRCUMFERENCE := PI * WHEEL_RADIUS * 2.0 # ≈ 1.41372

# --- Stabilization / hysteresis helpers ---
var seen_state := false
var seen_timer := 0.0
const SEEN_SWITCH_DELAY := 0.01

var last_nav_target := Vector3.INF
const NAV_RETARGET_EPS := 0.3

const SPEED_EPS := 0.01

# Simple aggression smoothing (avoid popping around thresholds)
var smoothed_aggression := 0
var aggression_timer := 0.0
const AGGR_SWITCH_DELAY := 0.01

func _ready() -> void:
	camera = get_viewport().get_camera_3d()
	player = Global.level.player if Global.level else null
	_init_hands()
	eye_sprite.play()
	initial_position = global_position
	initial_rotation = Vector3(0.0, rotation.y * 180.0 / PI, 0.0) # just to keep your export default meaning
	previous_position = initial_position
	previous_y_rotation = rotation.y

func _process(delta: float) -> void:
	# Keep UI bits light in _process
	screen.visible = !screen_off
	glow.visible = screen.visible
	glow_2.visible = screen.visible

	if camera and is_visible_in_tree() and !pursuing_employee:
		_update_hands(delta)

func _physics_process(delta: float) -> void:
	# --- Update RayCast to look at the player and resolve now ---
	if is_instance_valid(player):
		ray_cast_3d.look_at(player.CAMERA_CONTROLLER.global_position)
		ray_cast_3d.force_raycast_update()

	var raw_can_see = (ray_cast_3d.get_collider() is Player) and visible_on_screen_notifier_3d.is_on_screen()

	# Debounce visibility to prevent flapping
	if raw_can_see == seen_state:
		seen_timer = 0.0
	else:
		seen_timer += delta
		if seen_timer >= SEEN_SWITCH_DELAY:
			seen_state = raw_can_see
			seen_timer = 0.0
	can_see = seen_state

	# Aggression decision with simple smoothing (also respects server_room hiding)
	var target_aggr = _compute_target_aggression()
	if target_aggr != smoothed_aggression:
		aggression_timer += delta
		if aggression_timer >= AGGR_SWITCH_DELAY:
			smoothed_aggression = target_aggr
			aggression_timer = 0.0
	else:
		aggression_timer = 0.0
	aggression = smoothed_aggression

	# --- Motion analytics for wheels ---
	var current_y_rotation = rotation.y
	var delta_y_rotation = wrapf(current_y_rotation - previous_y_rotation, -PI, PI)
	var angular_velocity_y = delta_y_rotation / max(delta, 1e-6)

	var displacement = global_position - previous_position
	var forward_dir = -transform.basis.z.normalized() # -Z is forward in Godot 4
	var forward_speed = displacement.dot(forward_dir) / max(delta, 1e-6)

	_update_wheel_spin(delta, forward_speed, angular_velocity_y)

	previous_y_rotation = current_y_rotation
	previous_position = global_position

	# --- Particles glow intensity by distance ---
	var player_dist_sq: float = INF
	if is_instance_valid(player):
		player_dist_sq = global_position.distance_squared_to(player.global_position)
		gpu_particles_3d.draw_pass_1.material.set_shader_parameter(
			"distance_fade",
			sqrt(player_dist_sq)
		)

	# --- Behavior tree ---
	if pursuing_employee:
		_handle_employee_pursuit(delta)
		return

	match aggression:
		3:
			# Pursue when not seen; pause ticking when seen
			if !can_see:
				_walk_to_position(player.global_position, false, pursuit_speed_3, false)
				_start_ticking()
			else:
				_pause_ticking()
			if player_dist_sq < 0.49:
				player.jumpscare(jumpscare_reference.global_position, jumpscare_reference.global_rotation_degrees, delta)
			_show_attack_face(3)
			_face_camera_with_spin(head, 0.0)
			_face_camera_with_spin(hands, 180.0)
		2:
			if !can_see:
				var spd = remap(player.anxiety, 0.5, 0.85, pursuit_speed_2_min, pursuit_speed_2_max)
				_walk_to_position(player.global_position, false, spd, false)
				_start_ticking()
			else:
				_pause_ticking()
				_walk_to_position(initial_position, true, retreat_speed, true) # back away; face opposite of motion
			if player_dist_sq < 0.49:
				_show_attack_face(3)
				player.jumpscare(jumpscare_reference.global_position, jumpscare_reference.global_rotation_degrees, delta)
			else:
				_show_attack_face(2)
			_face_camera_with_spin(head, 0.0)
			_face_camera_with_spin(hands, 180.0)

		1:
			_pause_ticking()
			_walk_to_position(initial_position, true, retreat_speed, true)
			_show_attack_face(1)
			_face_camera_with_spin(head, 0.0)
		0:
			_pause_ticking()
			_walk_to_position(initial_position, true, retreat_speed, true)
			_show_idle_face()
			# Gently settle head toward a default orientation (avoid a pop)
			_lerp_head_to_default(delta)

	# Jumpscare proximity while player is already in JUMPSCARE
	if player.current_state == player.JUMPSCARE and player_dist_sq < 0.64:
		player.jumpscare(jumpscare_reference.global_position, jumpscare_reference.global_rotation_degrees, delta)

# --- Behavior helpers ---------------------------------------------------------

func _compute_target_aggression() -> int:
	if server_room and !server_room.player_on_floor:
		hide()
		return 0
	else:
		show()

	if player.anxiety >= 0.85:
		return 3
	elif player.anxiety >= 0.5:
		return 2
	elif player.anxiety >= 0.2:
		return 1
	else:
		return 0

func _handle_employee_pursuit(delta: float) -> void:
	if server_room.current_floor == pursuing_employee.worker_identity.stationed:
		show()
	else:
		hide()

	# fixed head for worker termination mode
	_show_attack_face(3)

	_walk_to_position(pursuing_employee.global_position, true, pursuit_speed_3, false)
	if global_position.distance_squared_to(pursuing_employee.global_position) < 9.0:
		pursuing_employee.global_position.y -= 100.0
		pursuing_employee.worker_identity.status = 1
		var data_center := Global.level as DataCenter
		if data_center:
			data_center.worker_terminated.emit(pursuing_employee.worker_identity)
		pursuing_employee = null
		global_position = initial_position
		# do not snap rotation here; let normal steering take over

func _show_attack_face(level: int) -> void:
	hands.show()
	eye_sprite.show()
	gpu_particles_3d.show()
	match level:
		3:
			if aggression_3_screen_texture: screen.texture = aggression_3_screen_texture
			glow.material_override.albedo_color = aggression_3_glow_color
		2:
			hands.hide() # per your original: hide hands for level 2
			if aggression_2_screen_texture: screen.texture = aggression_2_screen_texture
			glow.material_override.albedo_color = aggression_2_glow_color
		1:
			hands.hide()
			eye_sprite.hide()
			if aggression_1_screen_texture: screen.texture = aggression_1_screen_texture
			glow.material_override.albedo_color = aggression_1_glow_color

func _show_idle_face() -> void:
	hands.hide()
	eye_sprite.hide()
	gpu_particles_3d.hide()
	if aggression_0_screen_texture:
		screen.texture = aggression_0_screen_texture
	glow.material_override.albedo_color = aggression_0_glow_color

func _start_ticking() -> void:
	pass
func _pause_ticking() -> void:
	pass

# --- Navigation & steering ----------------------------------------------------

func _walk_to_position(target_position : Vector3, snap_at_end : bool, speed : float = 3.0, walk_backwards : bool = false, min_distance : float = 0.06) -> bool:
	# Retarget nav only when it changes significantly (reduces path flapping)
	if last_nav_target == Vector3.INF or last_nav_target.distance_squared_to(target_position) > NAV_RETARGET_EPS * NAV_RETARGET_EPS:
		navigation.target_position = target_position
		last_nav_target = target_position

	var dist_sq := global_position.distance_squared_to(target_position)

	if dist_sq > min_distance * min_distance or snap_at_end == false:
		var next = navigation.get_next_path_position()
		var dir = (next - global_position)
		if dir.length() > 0.001:
			dir = dir.normalized()
		else:
			dir = Vector3.ZERO

		velocity = dir * speed
		move_and_slide()

		# Yaw only if we are actually moving (prevents atan2(0,0) thrash)
		if velocity.length() > SPEED_EPS:
			var yaw = atan2(velocity.x, velocity.z)
			if walk_backwards:
				yaw += PI
			rotation.y = lerp_angle(rotation.y, yaw, 0.1)
		return false
	else:
		# Arrived: gently finish translating but DO NOT alter yaw here
		global_position = global_position.move_toward(target_position, get_physics_process_delta_time() * speed)
		velocity = Vector3.ZERO
		return true

# --- Head look-at with safe spin ---------------------------------------------

func _face_camera_with_spin(node: Node3D, spin_degrees: float) -> void:
	if node == null or camera == null:
		return

	var to_cam: Vector3 = camera.global_transform.origin - node.global_transform.origin
	if to_cam.length_squared() < 1e-8:
		return

	var dir := to_cam.normalized()

	# pick a safe up: project UP onto the plane perpendicular to dir, with fallback
	var up := Vector3.UP
	var up_proj := up - dir * up.dot(dir) # remove component along dir
	if up_proj.length_squared() < 1e-6:
		var alt: Vector3
		if abs(dir.dot(Vector3.FORWARD)) < 0.999:
			alt = Vector3.FORWARD
		else:
			alt = Vector3.RIGHT
		up_proj = alt - dir * alt.dot(dir)
	up_proj = up_proj.normalized()

	# Preserve scale across look_at (Godot normalizes the basis)
	var saved_scale := node.scale
	node.look_at(camera.global_transform.origin, up_proj)
	node.scale = saved_scale

	# apply spin around the view axis (world-space 'dir')
	var spin_radians := deg_to_rad(spin_degrees)
	if abs(spin_radians) > 1e-6:
		var spin_basis := Basis(dir, spin_radians)
		node.global_transform.basis = spin_basis * node.global_transform.basis

func _lerp_head_to_default(delta: float) -> void:
	# Ease head back to a neutral facing without popping
	var target = Vector3(0.0, -PI, 0.0) # ~(-180 deg yaw)
	var current = head.rotation
	head.rotation = Vector3(
		lerp(current.x, target.x, 5.0 * delta),
		lerp_angle(current.y, target.y, 5.0 * delta),
		lerp(current.z, target.z, 5.0 * delta)
	)

# --- Hands -------------------------------------------------------------------

func _init_hands() -> void:
	if randf() > 0.5:
		right_hand.frame = 5
	else:
		left_hand.frame = 5
	right_hand.play()
	left_hand.play()
	_reset_right_hand_interval()
	_reset_left_hand_interval()

func _update_hands(delta: float) -> void:
	# Rotate hands to face camera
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

func _reset_right_hand_interval() -> void:
	right_hand_interval = randf_range(0.2, 0.5)

func _reset_left_hand_interval() -> void:
	left_hand_interval = randf_range(0.2, 0.5)

# --- Wheels ------------------------------------------------------------------

func _update_wheel_spin(delta: float, forward_speed: float, angular_velocity_y: float) -> void:
	var axle_width = 0.5  # meters between wheels

	var wheel_spin_from_linear = (forward_speed / WHEEL_CIRCUMFERENCE) * TAU
	var wheel_spin_from_rotation = (angular_velocity_y * axle_width / 2.0) / WHEEL_CIRCUMFERENCE * TAU

	var right_wheel_spin = (-wheel_spin_from_linear + wheel_spin_from_rotation) * delta
	var left_wheel_spin  = (-wheel_spin_from_linear - wheel_spin_from_rotation) * delta

	right_wheel.rotate_x(right_wheel_spin)
	left_wheel.rotate_x(left_wheel_spin)
