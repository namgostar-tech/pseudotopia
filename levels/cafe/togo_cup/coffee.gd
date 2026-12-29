class_name Coffee
extends Beverage

func eat() -> void:
	super.eat()
	TaskManager.complete_task("drink_coffee")
