class_name InteractionRay
extends RayCast3D

var current_collider

signal interaction(interactable)

func _process(delta) -> void:
	Global.debug.add_property("Interacting",current_collider, 3)
	var collider = get_collider()
	if is_colliding() and (collider is Interactable or collider is Entity) :
		current_collider = collider
	else:
		current_collider = null
	if Input.is_action_just_pressed("interact") and is_instance_valid(current_collider) and current_collider.can_interact and Global.level and Global.level.player and Global.level.player.can_interact:
		current_collider.interact()
		interaction.emit(current_collider)
