class_name SillyDrink
extends Beverage

func eat():
	super.eat()
	get_tree().current_scene.player.CAFFEINE_TIMER.start()
	get_tree().current_scene.player.add_anxiety(0.333)
