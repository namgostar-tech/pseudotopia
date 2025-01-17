extends Consumable

func eat():
	super.eat()
	TaskManager.complete_task("drink_coffee")
