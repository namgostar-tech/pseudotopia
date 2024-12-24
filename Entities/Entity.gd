class_name Entity
extends CharacterBody3D

@export var health : float = 10.0
@export var speed : float = 1.3
@export var acceleration : float = 10

@export var animation_tree : AnimationTree
@export var animation_player : AnimationPlayer
@export var COLLISION_SHAPE_3D : CollisionShape3D

@onready var navigation: NavigationAgent3D = $NavigationAgent3D
@onready var skeleton: Skeleton3D = $Human/metarig/Skeleton3D
@onready var label: Label = $Label

var head
var PLAYER : Player
var current_head_rotation: Quaternion

var can_interact : bool = true


func _ready():
	PLAYER = get_tree().current_scene.player
	head = skeleton.find_bone("spine.005")
	var initial_head_pose = skeleton.global_transform * skeleton.get_bone_global_pose_no_override(head)
	current_head_rotation = initial_head_pose.basis.get_rotation_quaternion()
	idle(0)
	
func idle(delta):
	# Default state where the entity is stationary
	play_animation("idle", 0.2)

func look_at_target(target, delta):
	# Rotate head to look at target
	var head_pose: Transform3D = skeleton.global_transform * skeleton.get_bone_global_pose_no_override(head)
	var target_transform = head_pose.looking_at(PLAYER.global_position + Vector3.UP * 1.2, Vector3.UP, true)
	
	var target_head_rotation = lerp(head_pose.basis.get_rotation_quaternion(), target_transform.basis.get_rotation_quaternion(), 0.5)
	
	current_head_rotation = current_head_rotation.slerp(target_head_rotation, delta * 5)
	
	var interpolated_transform = Transform3D(Basis(current_head_rotation), head_pose.origin)

	skeleton.set_bone_global_pose_override(head, skeleton.global_transform.affine_inverse() * interpolated_transform, 1.0, true)

func walk_to(target, delta):
	# Controlled movement at a standard speed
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
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		play_animation("interact")
		print("YIPPEE!!")
		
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

func dialogue():
	# Triggering and engaging in conversations with other entities (NPCs, players)
	pass

# Advanced Movement

func swim():
	# Movement through water, potentially with different swimming styles
	pass

func climb():
	# Ascending vertical surfaces or ladders
	pass

func fly():
	# For airborne entities, with different flight styles and maneuverability
	pass

func vault():
	# Jumping over obstacles, potentially with a variety of techniques
	pass

func roll():
	# Dodging attacks or navigating tight spaces
	pass

# Interactions

func pick_up():
	# Collecting objects (items, weapons, etc.)
	pass

func drop():
	# Dropping objects (items, weapons, etc.)
	pass

func interact():
	# Activating objects, triggering events, or using interactive elements in the environment
	pass

func push():
	# Moving objects, either for puzzles or combat
	pass

func pull():
	# Moving objects, either for puzzles or combat
	pass

func use_item():
	# Consuming items, equipping weapons, or activating consumable abilities
	pass

# Perception & Awareness

func sight():
	# Detecting nearby entities or objects within a field of view
	pass

func hearing():
	# Detecting sounds from the environment (e.g., footsteps, enemy attacks)
	pass

# State & Health

func get_health():
	# Returns current health points
	pass

func take_damage(damage):
	# Applies damage to the entity's health
	pass

func get_stamina():
	# Returns current stamina points
	pass

func use_stamina(cost):
	# Consumes stamina for actions like running or jumping
	pass

func apply_status_effect(effect):
	# Applies a status effect to the entity
	pass

func remove_status_effect(effect):
	# Removes a status effect from the entity
	pass

func get_inventory():
	# Returns the entity's inventory
	pass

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
		"interact":
			animation_tree["parameters/interact_oneshot/request"] = AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
	if duration != 0.0:
		var tween = get_tree().create_tween()
		tween.tween_property(animation_tree, parameter_path, new_param_value, duration)
		
func play_sound(sound_name):
	# Plays a sound effect based on the given name
	pass

func spawn_particle_effect(effect_name):
	# Spawns a particle effect at the entity's position
	pass
