class_name Coffee
extends Beverage

func eat():
	super.eat()
	TaskManager.complete_task("drink_coffee")
