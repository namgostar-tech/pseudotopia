class_name Entity
extends CharacterBody3D

@export var health : float = 10.0
@export var COLLISION_SHAPE_3D : CollisionShape3D

var PLAYER : Player

var can_interact : bool = true

func _ready():
	PLAYER = get_tree().current_scene.player

func idle():
	# Default state where the entity is stationary
	pass

func walk():
	# Controlled movement at a standard speed
	pass

func run():
	# Sprinting, increased movement speed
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

func play_animation(animation_name):
	# Plays an animation based on the given name
	pass

func play_sound(sound_name):
	# Plays a sound effect based on the given name
	pass

func spawn_particle_effect(effect_name):
	# Spawns a particle effect at the entity's position
	pass
