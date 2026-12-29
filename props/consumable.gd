class_name Consumable
extends Drop

@export var EATING_TIME : float = 1.0
@export var CALORIES : float = 100
@export var anxiety_factor : float = 0.3
@export var byproduct : Item


func eat() -> void:
	PLAYER.total_calories += CALORIES
	if quantity > 1:
		quantity -= 1
		update_quantity_label()
	else:
		await get_tree().create_timer(0.02).timeout
		queue_free()
	if byproduct:
		PLAYER.summon_drop(byproduct)
	PLAYER.add_anxiety(PLAYER.anxiety * anxiety_factor * -1.0)
