## Base class for physical, raycast-targetable interactive world objects.
##
## Responds to player crosshair interactions and emits interacted signals.
class_name Interactable
extends RigidBody3D

## Collision shape associated with interaction bounds.
@export var COLLISION_SHAPE_3D: CollisionShape3D

## If false, interaction raycasts ignore this object.
@export var can_interact: bool = true

## Cached reference to active player controller.
var PLAYER: Player

## Cached reference to active GameScene root.
var current_scene: GameScene

## Emitted when player triggers an interaction with this object.
signal interacted

func _ready() -> void:
	var cur = get_tree().current_scene
	if cur is GameScene:
		current_scene = cur
	if cur and "player" in cur:
		PLAYER = cur.player

## Triggers the interaction behavior. Override in child classes or connect to signal.
func interact() -> void:
	interacted.emit()

		
