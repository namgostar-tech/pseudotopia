class_name Entity
extends CharacterBody3D

@export var health : float = 10.0
@export var speed : float = 1.3
@export var acceleration : float = 10
@export var skeleton : Skeleton3D
@export var animation_tree : AnimationTree
@export var animation_player : AnimationPlayer
@export var COLLISION_SHAPE_3D : CollisionShape3D

@export var path : Path3D

@onready var navigation: NavigationAgent3D = $NavigationAgent3D
@onready var label: Label = $Label

var head
var PLAYER : Player
var current_head_rotation: Quaternion

var can_interact : bool = true
var holding_out_hand : bool = false
var current_path_offset : float = 0.0

func _ready():
	Dialogic.signal_event.connect(_on_dialogue)
	PLAYER = get_tree().current_scene.player
	head = skeleton.find_bone("spine.005")
	var initial_head_pose = skeleton.global_transform * skeleton.get_bone_global_pose_no_override(head)
	current_head_rotation = initial_head_pose.basis.get_rotation_quaternion()
	idle(0)
	
func idle(delta):
	# Default state where the entity is stationary
	play_animation("idle", 0.2)

func work(delta):
	play_animation("working", 0.2)
	skeleton.clear_bones_global_pose_override()

func face_target(target):
	var target_position = (target.global_position * Vector3(1, 0, 1)) + global_position * Vector3.UP
	look_at(target_position, Vector3.UP, true)

func look_at_target(target, delta):
	# Rotate head to look at target
	var head_pose: Transform3D = skeleton.global_transform * skeleton.get_bone_global_pose_no_override(head)
	var target_transform = head_pose.looking_at(PLAYER.global_position + Vector3.UP * 1.2, Vector3.UP, true)
	
	var target_head_rotation = lerp(head_pose.basis.get_rotation_quaternion(), target_transform.basis.get_rotation_quaternion(), 0.8)
	
	current_head_rotation = current_head_rotation.slerp(target_head_rotation, delta * 5)
	
	var interpolated_transform = Transform3D(Basis(current_head_rotation), head_pose.origin)

	skeleton.set_bone_global_pose_override(head, skeleton.global_transform.affine_inverse() * interpolated_transform, 1.0, true)

func walk_to(target, delta):
	# Controlled movement at a standard speed
	skeleton.clear_bones_global_pose_override()
	if target:
		var direction = Vector3()
		
		navigation.target_position = target.global_position
		
		direction = navigation.get_next_path_position() - global_position
		direction = direction.normalized()
		
		velocity = velocity.lerp(direction * speed, acceleration * delta)
		move_and_slide()
		rotation.y = lerp_angle(rotation.y, atan2(velocity.x,velocity.z), .1)
		play_animation("walk", 0.2)
		
func get_nav_path_colliders(delta : float):
	var nav_path_array : PackedVector3Array = navigation.get_current_navigation_path()
	if nav_path_array:
		var bullet : NavPathBullet
		if !get_tree().current_scene.has_node("NavPathBullet"):
			bullet = NavPathBullet.new()
			bullet.radius = COLLISION_SHAPE_3D.shape.radius
			get_tree().current_scene.add_child(bullet)
		else:
			bullet = get_tree().current_scene.get_node("NavPathBullet")
		bullet.increment_step(nav_path_array, delta)
		label.text = str("Current Colliders: " + str(bullet.current_colliders) + "\nTesting Colliders: " + str(bullet.testing_colliders))

func _process(delta: float) -> void:
	get_nav_path_colliders(delta)

func _physics_process(delta: float) -> void:
	animation_tree["parameters/hold_out_hand/add_amount"] = lerpf(animation_tree["parameters/hold_out_hand/add_amount"], int(holding_out_hand), delta * 5)

func _on_dialogue(arg : String):
	pass

func run():
	# Sprinting, increased movement speeds
	pass

func jump():
	# Vertical movement, potentially with various jump types (high, short, long)
	pass

func attack():
	# Initiating combat actions, including melee strikes, ranged attacks, or special abilities
	pass

func die():
	# Handling death, including animation, death effects, and potential loot drops
	pass

func interact():
	play_animation("interact")

# Animation & Visuals

func play_animation(animation_name, duration : float = 0.0):
	var parameter_path : String
	var new_param_value : float
	match animation_name:
		"idle":
			parameter_path = "parameters/idletowalk/blend_amount"
			new_param_value = 0
		"walk":
			parameter_path = "parameters/idletowalk/blend_amount"
			new_param_value = 1
		"working":
			parameter_path = "parameters/idletoworking/blend_amount"
			new_param_value = 1
		"interact":
			animation_tree["parameters/interact_oneshot/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
	if duration != 0.0:
		var tween = get_tree().create_tween().set_parallel(true)
		tween.tween_property(animation_tree, parameter_path, new_param_value, duration)
		if animation_name != "working":
			tween.tween_property(animation_tree, "parameters/idletoworking/blend_amount", 0, duration)
		
func play_sound(sound_name):
	# Plays a sound effect based on the given name
	pass

func spawn_particle_effect(effect_name):
	# Spawns a particle effect at the entity's position
	pass
