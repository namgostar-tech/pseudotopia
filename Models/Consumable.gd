class_name Consumable
extends Drop

@export var EATING_TIME : float = 1.0
@export var CALORIES : float = 100

func eat():
	PLAYER.total_calories += CALORIES
	if quantity > 1:
		quantity -= 1
	else:
		queue_free()
