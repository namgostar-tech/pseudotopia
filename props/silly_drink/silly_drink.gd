class_name SillyDrink
extends Beverage

func eat() -> void:
	super.eat()
	if Global.level and Global.level.player:
		Global.level.player.CAFFEINE_TIMER.start()
		Global.level.player.add_anxiety(0.333)
