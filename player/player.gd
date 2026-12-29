class_name Player

extends CharacterBody3D

@export var MOUSE_SENSITIVITY : float = 1.0
@export var JOYSTICK_SENSITIVITY : float =  5.0
@export var camera_height : float = 1.5
@export var TILT_LOWER_LIMIT := deg_to_rad(-90.0)
@export var TILT_UPPER_LIMIT := deg_to_rad(90.0)
@export var CAMERA_CONTROLLER : Node3D
@export var CAMERA : Camera3D
@export var ANIMATION_PLAYER : AnimationPlayer
@export var CROUCH_SHAPECAST : Node3D
@export var PAUSE_MENU : Control
@export var RETICLE : Control
@export var INTERACTION_RAY : InteractionRay
@export var STATE_MACHINE : StateMachine
@export var INVENTORY_INTERFACE : InventoryInterface
@export var HAND : Node3D
@export var HAND_REFERENCE : Node3D
@export var PHONE_REFERENCE : Node3D
@export var FOOD_REFERENCE : Node3D
@export var VAPE_REFERENCE : Node3D
@export var PHONE_VIEWPORT : SubViewport
@export var PHONE_CONTAINER : SubViewportContainer
@export var PHONE_OS : OperatingSystem
@export var EYES_CLOSED : ColorRect
@export var VIGNETTE: TextureRect
@export var NOTIFICATION: Notification
@export var FOOTSTEP_PLAYER : AudioStreamPlayer3D
@export var SHARPEN: ColorRect
@export var ANXIETY_METER: AnxietyMeter
@export var JUMPSCARE_BLACKOUT: ColorRect
@export var JUMPSCARE_TIMER: Timer
@export var VAPE_TIMER: Timer
@export var VAPE_TIMEOUT: Timer
@export var VAPE_CLOUDS : Node3D
@export var LOCAL_VAPE_CLOUD : GPUParticles3D
@export var CAFFEINE_TIMER : Timer
@export var caffeine_min_timescale : float
@export var flash_text_curve : Curve

@onready var pick_up_sound: AudioStreamPlayer3D = $Sounds/PickUpSound
@onready var munching: AudioStreamPlayer3D = $Sounds/Munching
@onready var vaping_sound: AudioStreamPlayer3D = $Sounds/Vaping
@onready var vape_exhale: AudioStreamPlayer3D = $Sounds/VapeExhale
@onready var walking_player_state: WalkingPlayerState = $PlayerStateMachine/WalkingPlayerState
@onready var sprinting_player_state: SprintingPlayerState = $PlayerStateMachine/SprintingPlayerState
@onready var crouching_player_state: CrouchingPlayerState = $PlayerStateMachine/CrouchingPlayerState
@onready var jumping_player_state: JumpingPlayerState = $PlayerStateMachine/JumpingPlayerState
@onready var climbing_player_state: ClimbingPlayerState = $PlayerStateMachine/ClimbingPlayerState
@onready var operating_player_state: OperatingPlayerState = $PlayerStateMachine/OperatingPlayerState
@onready var in_menu_player_state: InMenuPlayerState = $PlayerStateMachine/InMenuPlayerState
@onready var text_flashes: TextFlashes = $TextFlashes
@onready var coffee_slurp: AudioStreamPlayer3D = $Sounds/CoffeeSlurp
@onready var coffee_exhale: AudioStreamPlayer3D = $Sounds/CoffeeExhale
@onready var tutorial: Control = $Tutorial

var player_speeds_at_start : Dictionary = {}

enum {IDLE, WALKING, SPRINTING, CROUCHING, JUMPING, CLIMBING, OPERATING, IN_MENU, JUMPSCARE}

var fall_in_basement : bool = false
var balance : int = 0
var operable : Operable = null
var total_calories : float = 0.0
var current_state : int = IDLE
var current_animation : int = WALKING
var looking_at_phone : bool = false
var phone_in_hand : bool = false
var eating : bool = false
var vaping : bool = false
var was_vaping : bool = false
var can_interact : bool = false
var can_eat : bool = false
var can_vape : bool = true
var hand_pos_index : int = 0
var hand_new_pos_index : int = 0
var food_ref_at_start : Vector3
var input_dir : Vector2
var _mouse_input : bool = false
var _controller_input : bool = false
var _rotation_input : float
var _tilt_input : float
var _mouse_rotation : Vector3
var _player_rotation : Vector3
var _camera_rotation : Vector3
var head_bobbing_vector : Vector2
var hand_bobbing_vector : Vector2
var head_bobbing_index : float = 0.0
var curr_event : InputEvent
var food_tween : Tween
var anxiety : float = 0.0
var vape_cloud_index : int = 0
var stock_balances : Dictionary = {
	"A" : 0.0,
	"B" : 0.0,
	"C" : 0.0
}

var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")

var last_sin_value := 0.0

signal player_ready
signal footstep

func _unhandled_input(event: InputEvent) -> void:
	curr_event = event
	_mouse_input = curr_event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED
	_controller_input = curr_event is InputEventJoypadMotion
	if _mouse_input:
		var screen_size = Vector2.ONE
		if get_tree().root.content_scale_mode == Window.CONTENT_SCALE_MODE_VIEWPORT:
			screen_size = Vector2(DisplayServer.window_get_size()) / Vector2(get_viewport().content_scale_size)
		_rotation_input = (-curr_event.relative.x * MOUSE_SENSITIVITY) * screen_size.x / 10
		_tilt_input = (-curr_event.relative.y * MOUSE_SENSITIVITY) * screen_size.y / 10

func _input(event):
	if event.is_action_pressed("exit"):
		PAUSE_MENU.pause()

func update_camera(delta) -> void:
	CAMERA_CONTROLLER.rotation.z = 0.0
	CAMERA_CONTROLLER.position.x = lerpf(CAMERA_CONTROLLER.position.x, head_bobbing_vector.x, delta * 5)
	CAMERA_CONTROLLER.position.y = lerpf(CAMERA_CONTROLLER.position.y, head_bobbing_vector.y + camera_height, delta * 5)
	
	# FIX SWAY IMPLEMENTATION! :D
	
	var current_sin_value = sin(head_bobbing_index)
	
	head_bobbing_index += delta * clampf(velocity.length(), 0, 4) * 3
	head_bobbing_vector.x = sin(head_bobbing_index) * 0.01 * clampf(Vector2(velocity.x, velocity.z).length(), 0, 3) * int(is_on_floor())
	head_bobbing_vector.y = ((sin(head_bobbing_index * 2) * 0.05 * clampf(Vector2(velocity.x, velocity.z).length(), 0, 3)) * int(is_on_floor()))
	hand_bobbing_vector.x = cos(head_bobbing_index) * -0.002 * clampf(Vector2(velocity.x, velocity.z).length(), 0, 3) * int(is_on_floor())
	hand_bobbing_vector.y = ((cos(head_bobbing_index * 2) * -0.0075 * clampf(Vector2(velocity.x, velocity.z).length(), 0, 3)) * int(is_on_floor()))
	
	if ((last_sin_value > 0 and current_sin_value <= 0) or (last_sin_value < 0 and current_sin_value >= 0)) and is_on_floor() and velocity.length() > 0:
		footstep.emit()
	
	last_sin_value = current_sin_value
	
func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	CROUCH_SHAPECAST.add_exception($".")
	INTERACTION_RAY.interaction.connect(on_player_interaction)
	footstep.connect(play_footstep_noise)
	VAPE_TIMER.timeout.connect(start_vape_timeout)
	VAPE_TIMEOUT.timeout.connect(end_vape_timeout)
	food_ref_at_start = FOOD_REFERENCE.position
	CAMERA_CONTROLLER.position.y = camera_height
	_player_rotation = rotation
	EYES_CLOSED.show()
	VIGNETTE.show()
	player_speeds_at_start = {
		"walking" : walking_player_state.SPEED,
		"sprinting" : sprinting_player_state.SPEED,
		"crouching" : crouching_player_state.SPEED,
		"jumping" : jumping_player_state.SPEED,
		"climbing" : climbing_player_state.SPEED
	}
	player_ready.emit()
	await get_tree().create_timer(0.01).timeout
	open_eyes(1)
	PAUSE_MENU.resume()
	
func on_player_interaction(interactable):
	pass

func play_footstep_noise():
	FOOTSTEP_PLAYER.play()

var time_accumulator := 0.0

func get_sine_variation(base_value: float, factor: float, delta: float) -> float:
	time_accumulator += delta
	var variation := sin(time_accumulator) * factor
	return base_value + variation

func _process(delta):
	var anxiety_sine_var = get_sine_variation(anxiety, anxiety * 0.3, delta * 5)
	SHARPEN.material["shader_parameter/blur_sharp"] = remap(anxiety_sine_var, 0.0, 1.0, -1.0, -5.0)
	SHARPEN.material["shader_parameter/pixel"] = remap(anxiety, 0.0, 1.0, 1.0, 3.0)
	SHARPEN.material["shader_parameter/saturation"] = remap(anxiety_sine_var, 0.0, 1.0, 1.0, 0.3)
	SHARPEN.material["shader_parameter/temperature"] = remap(anxiety_sine_var, 0.0, 1.0, 1.0, 0.8)
	if HAND.get_child_count() > 0:
		var item = HAND.get_child(0)
		phone_in_hand = item is Phone
	else:
		phone_in_hand = false
		

func add_anxiety(add_level : float):
	var new_level = clampf(anxiety + add_level, 0.0, 1.0)
	if add_level > 0.1:
		text_flashes.flash_text()
	elif add_level > 0.0:
		if randf() < flash_text_curve.sample(new_level):
			text_flashes.flash_text()
	anxiety = new_level
	ANXIETY_METER.anxiety = anxiety

func _physics_process(delta):
	Global.debug.add_property("Velocity","%.2f" % velocity.length(), 2)
	Global.debug.add_property("Calories", total_calories, 5)
	total_calories -= STATE_MACHINE.CURRENT_STATE.CALORIES_COST * delta
	
	eating = Input.is_action_pressed("eat") and \
	can_eat == true and \
	HAND.get_child_count() > 0 and \
	HAND.get_child(0) is Consumable 
	
	vaping = Input.is_action_pressed("eat") and \
	can_eat == true and \
	can_vape == true and \
	HAND.get_child_count() > 0 and \
	HAND.get_child(0) is GoopBar and \
	HAND.get_child(0).item.custom_data["level"] > 0.0
	
	if HAND.get_child_count() > 0:
		var item = HAND.get_child(0)
		if looking_at_phone:
			item.position.x = lerpf(item.position.x, 0, delta * 20)
			item.position.y = lerpf(item.position.y, 0, delta * 20)
			item.rotation.y = lerp_angle(item.rotation.y, 0, delta * 20)
			item.rotation.z = lerp_angle(item.rotation.z, 0, delta * 20)
			item.rotation.x = lerp_angle(item.rotation.x, 0, delta * 20)
		else:
			item.position.x = lerpf(item.position.x, hand_bobbing_vector.x + item.item.custom_position.x, delta * 8)
			item.position.y = lerpf(item.position.y, hand_bobbing_vector.y + item.item.custom_position.y, delta * 8)
			item.position.z = lerpf(item.position.z, item.item.custom_position.z, delta * 8)
			item.rotation.y = lerp_angle(item.rotation.y, (_rotation_input * -0.01) + deg_to_rad(item.item.custom_rotation_degrees.y), delta * 20)
			item.rotation.z = lerp_angle(item.rotation.z, (_rotation_input * -0.002) + deg_to_rad(item.item.custom_rotation_degrees.z), delta * 20)
			item.rotation.x = lerp_angle(item.rotation.x, (_tilt_input * 0.04) + deg_to_rad(item.item.custom_rotation_degrees.x), delta * 5)

	
	if !CAFFEINE_TIMER.is_stopped():
		Engine.time_scale = remap(CAFFEINE_TIMER.time_left, 0.0, 15.0, 1.0, caffeine_min_timescale)
		walking_player_state.SPEED = remap(CAFFEINE_TIMER.time_left, 0.0, 15.0, player_speeds_at_start["walking"], (player_speeds_at_start["walking"] / caffeine_min_timescale) * 1.3)
		sprinting_player_state.SPEED = remap(CAFFEINE_TIMER.time_left, 0.0, 15.0, player_speeds_at_start["sprinting"], (player_speeds_at_start["sprinting"] / caffeine_min_timescale) * 1.3)
		crouching_player_state.SPEED = remap(CAFFEINE_TIMER.time_left, 0.0, 15.0, player_speeds_at_start["crouching"], (player_speeds_at_start["crouching"] / caffeine_min_timescale) * 1.3)
		jumping_player_state.SPEED = remap(CAFFEINE_TIMER.time_left, 0.0, 15.0, player_speeds_at_start["jumping"], (player_speeds_at_start["jumping"] / caffeine_min_timescale) * 1.3)
		climbing_player_state.SPEED = remap(CAFFEINE_TIMER.time_left, 0.0, 15.0, player_speeds_at_start["climbing"], (player_speeds_at_start["climbing"] / caffeine_min_timescale) * 1.3)
	else:
		#Engine.time_scale = 1.0
		walking_player_state.SPEED = player_speeds_at_start["walking"]
		sprinting_player_state.SPEED = player_speeds_at_start["sprinting"]
		crouching_player_state.SPEED = player_speeds_at_start["crouching"]
		jumping_player_state.SPEED = player_speeds_at_start["jumping"]
		climbing_player_state.SPEED = player_speeds_at_start["climbing"]
	
	if eating:
		tween_hand(FOOD_REFERENCE, 0.21, 1)
	else:
		FOOD_REFERENCE.position.y = food_ref_at_start.y
		FOOD_REFERENCE.rotation.x = 0.0
		if food_tween and food_tween.is_valid():
			food_tween.kill()
	
	if looking_at_phone:
		#move_hand(PHONE_REFERENCE, 5, delta)
		tween_hand(PHONE_REFERENCE, 0.21, 2)
	elif vaping:
		if VAPE_TIMER.is_stopped():
			VAPE_TIMER.start(HAND.get_child(0).item.custom_data["duration"])
		was_vaping = true
		tween_hand(VAPE_REFERENCE, 0.21, 1)
		HAND.get_child(0).item.custom_data["level"] -= HAND.get_child(0).item.custom_data["use_amount"] * delta
		add_anxiety((HAND.get_child(0).item.custom_data["anxiety_deduction"]) / 1.8)
	elif !eating:
		#move_hand(HAND_REFERENCE, 10, delta)
		tween_hand(HAND_REFERENCE, 0.21, 0)
	
	if !vaping:
		if was_vaping:
			exhale_vape()
			was_vaping = false
		VAPE_TIMER.stop()
		vaping_sound.stop()
	
	var first_incomplete = TaskManager.get_first_incomplete_task()
	if first_incomplete and first_incomplete is Dictionary:
		if first_incomplete["name"] != "Wait for Further Instruction" and Global.level:
			add_anxiety(Global.level.passive_anxiety)

func start_vape_timeout():
	VAPE_TIMEOUT.start()
	can_vape = false
	
func end_vape_timeout():
	can_vape = true

func player_vape():
	var goop_bar : GoopBar
	if HAND.get_child_count() > 0 and HAND.get_child(0) is GoopBar:
		goop_bar = HAND.get_child(0)
		VAPE_TIMER.start(HAND.get_child(0).item.custom_data["duration"])
	if !vaping_sound.playing:
		vaping_sound.play()

func exhale_vape():
	vape_cloud_index = (vape_cloud_index + 1) % 4
	var vape_cloud : GPUParticles3D = VAPE_CLOUDS.get_child(vape_cloud_index)
	vape_cloud.amount_ratio = clamp(remap(VAPE_TIMER.time_left, 0.0, 3.0, 1.0, 0.2), 0.2, 1.0)
	LOCAL_VAPE_CLOUD.amount_ratio = clamp(remap(VAPE_TIMER.time_left, 0.0, 3.0, 1.0, 0.2), 0.2, 1.0)
	vape_cloud.restart()
	vape_cloud.emitting = true
	vape_exhale.play()
	LOCAL_VAPE_CLOUD.restart()
	LOCAL_VAPE_CLOUD.emitting = true

func player_eat():
	FOOD_REFERENCE.position.y = food_ref_at_start.y
	FOOD_REFERENCE.rotation.x = 0.0
	var eating_time = 1.0
	if !eating and food_tween.is_valid():
		food_tween.kill()
	if HAND.get_child_count() > 0 and HAND.get_child(0) is Consumable:
		eating_time = HAND.get_child(0).EATING_TIME
	if food_tween:
		food_tween.kill()
		food_tween = null
	if HAND.get_child_count() > 0 and HAND.get_child(0) is Consumable and HAND.get_child(0) is not Beverage:
		food_tween = get_tree().create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_parallel(false).set_loops(8)
		if eating:
			munching.play()
			food_tween.tween_property(FOOD_REFERENCE, "position:y", food_ref_at_start.y + 0.03, eating_time / 16.0)
			food_tween.tween_property(FOOD_REFERENCE, "position:y", food_ref_at_start.y, eating_time / 16.0)
			await food_tween.finished
		else:
			munching.stop()
	elif HAND.get_child_count() > 0 and HAND.get_child(0) is Consumable:
		food_tween = get_tree().create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).set_parallel(true)
		if eating:
			coffee_slurp.play()
			food_tween.tween_property(FOOD_REFERENCE, "position:y", food_ref_at_start.y + 0.03, eating_time)
			food_tween.tween_property(FOOD_REFERENCE, "rotation_degrees:x", 60.0, eating_time)
			await food_tween.finished
		else:
			coffee_slurp.stop()
	food_tween.kill()
	food_tween = null
	if HAND.get_child_count() > 0 and HAND.get_child(0) is Consumable and !food_tween and eating:
		HAND.get_child(0).eat()
		eating = false

func tween_hand(new_reference : Node3D, duration, hpi):
	if hand_pos_index != hpi and hand_new_pos_index != hpi:
		hand_new_pos_index = hpi
		var tween = get_tree().create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT).set_parallel(true)
		tween.tween_property(CAMERA, "rotation", Vector3.ZERO, duration)
		tween.tween_property(HAND, "transform", new_reference.transform, duration)
		await get_tree().create_timer(duration).timeout
		if eating:
			player_eat()
		else:
			if coffee_slurp.playing:
				coffee_slurp.stop()
				if HAND.get_child_count() == 0 and !INVENTORY_INTERFACE.visible:
					coffee_exhale.play()
			if munching.playing:
				munching.stop()
				if HAND.get_child_count() == 0 and !INVENTORY_INTERFACE.visible:
					coffee_exhale.play()
		if vaping:
			player_vape()
		hand_pos_index = hpi
	elif hand_pos_index == hpi and hand_new_pos_index == hpi:
		CAMERA.rotation = Vector3.ZERO
		HAND.transform = new_reference.transform

func summon_drop(new_item : Item):
	var drop = new_item.drop.instantiate()
	drop.item = new_item.duplicate()
	get_tree().root.add_child(drop)
	drop.rotation_degrees.x = randf_range(-10, 10)
	drop.rotation_degrees.y = randf_range(-10, 10)
	drop.rotation_degrees.z = randf_range(-10, 10)
	drop.global_position = (CAMERA_CONTROLLER.global_transform.basis * (Vector3.FORWARD * 0.75)) + CAMERA_CONTROLLER.global_position


func move_hand(new_reference : Node3D, time_mult, delta):
	CAMERA.rotation.z = lerpf(CAMERA.rotation.z, 0.0, delta * 5)
	CAMERA.rotation.x = lerpf(CAMERA.rotation.x, 0.0, delta * 5)
	HAND.global_position = lerp(HAND.global_position, new_reference.global_position, delta * 4 * time_mult)
	HAND.global_rotation.x = lerp_angle(HAND.global_rotation.x, new_reference.global_rotation.x, delta * time_mult)
	HAND.global_rotation.y = lerp_angle(HAND.global_rotation.y, new_reference.global_rotation.y, delta * time_mult)
	HAND.global_rotation.z = lerp_angle(HAND.global_rotation.z, new_reference.global_rotation.z, delta * time_mult)

func open_eyes(duration : float):
	EYES_CLOSED.modulate.a = 1.0
	var tween = get_tree().create_tween().set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN).set_parallel(false)
	tween.tween_interval(0.5)
	tween.tween_property(EYES_CLOSED, "modulate:a", 0.0, duration)
	tween.tween_callback(EYES_CLOSED.hide)
	
func close_eyes(dying : bool = false):
	EYES_CLOSED.show()
	var tween = get_tree().create_tween().set_trans(Tween.TRANS_LINEAR).set_ease(Tween.EASE_IN)
	tween.tween_property(EYES_CLOSED, "modulate", Color(1.0, 1.0, 1.0, 1.0), 1)
	await tween.finished
	if current_state == JUMPSCARE:
		get_tree().change_scene_to_file("res://menus/death_menu.tscn")

func update_gravity(delta) -> void:
	velocity.y -= gravity * delta
	
func update_input() -> void:
	input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	if _controller_input:
		var _joystick_input = Input.get_vector("look_left", "look_right", "look_up", "look_down")
		_rotation_input = -_joystick_input.x * JOYSTICK_SENSITIVITY
		_tilt_input = -_joystick_input.y * JOYSTICK_SENSITIVITY
	
	Global.debug.add_property("RotationInput", _rotation_input, 6)
	
	_mouse_rotation.x += _tilt_input * 0.01
	_mouse_rotation.y += _rotation_input * 0.01
	
	_player_rotation += Vector3(0.0,_mouse_rotation.y,0.0)
	_camera_rotation += Vector3(_mouse_rotation.x,0.0,0.0)
	
	_camera_rotation.x = clamp(_camera_rotation.x, TILT_LOWER_LIMIT, TILT_UPPER_LIMIT)

	CAMERA_CONTROLLER.transform.basis = Basis.from_euler(_camera_rotation)
	global_transform.basis = Basis.from_euler(_player_rotation)
	
	_mouse_rotation = Vector3.ZERO
	_rotation_input = 0.0	
	_tilt_input = 0.0
	
func update_velocity(speed: float, acceleration: float, deceleration: float, delta, freeze : bool = false) -> void:
	var direction = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if freeze:
		direction = Vector3.ZERO
	if direction:
		velocity.x = lerp(velocity.x,direction.x * speed, acceleration)
		velocity.z = lerp(velocity.z,direction.z * speed, acceleration)
	else:
		velocity.x = move_toward(velocity.x, 0, deceleration)
		velocity.z = move_toward(velocity.z, 0, deceleration)
	move_and_slide()
	for col_idx in get_slide_collision_count():
		var col := get_slide_collision(col_idx)
		if col.get_collider() is RigidBody3D:
			col.get_collider().apply_impulse(-col.get_normal() * 10 * delta, col.get_position() - col.get_collider().global_position)

func jumpscare(target_position, target_rotation, delta):
	if JUMPSCARE_TIMER.is_stopped():
		JUMPSCARE_TIMER.start()
		JUMPSCARE_TIMER.timeout.connect(end_jumpscare)
		add_anxiety(1)
		if Global.level and Global.level.anxiety_theme:
			Global.level.anxiety_theme.stop()
	STATE_MACHINE.on_child_transition("JumpscarePlayerState")
	CAMERA_CONTROLLER.global_position = lerp(CAMERA_CONTROLLER.global_position, target_position, delta * 10)
	CAMERA_CONTROLLER.global_rotation_degrees = lerp(CAMERA_CONTROLLER.global_rotation_degrees, target_rotation, delta * 10)
	CAMERA.rotation_degrees.z = lerpf(CAMERA.rotation_degrees.z, randf_range(-40.0, 40.0), delta * 20)

func end_jumpscare(fell_in_basement : bool = false):
	fall_in_basement = fell_in_basement
	STATE_MACHINE.on_child_transition("JumpscarePlayerState")
	JUMPSCARE_BLACKOUT.show()
	ANXIETY_METER.flatline()
	await get_tree().create_timer(1.0).timeout
	close_eyes(true)
