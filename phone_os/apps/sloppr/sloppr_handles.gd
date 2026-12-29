class_name SlopprHandles
extends Resource

## Stores the 12 per-category Sloppr handle lists outside sloppr.gd.
@export var sports: PackedStringArray = PackedStringArray()
@export var food: PackedStringArray = PackedStringArray()
@export var fashion: PackedStringArray = PackedStringArray()
@export var nature: PackedStringArray = PackedStringArray()
@export var fitness: PackedStringArray = PackedStringArray()
@export var tech: PackedStringArray = PackedStringArray()
@export var art: PackedStringArray = PackedStringArray()
@export var travel: PackedStringArray = PackedStringArray()
@export var memes: PackedStringArray = PackedStringArray()
@export var beauty: PackedStringArray = PackedStringArray()
@export var animals: PackedStringArray = PackedStringArray()
@export var decor: PackedStringArray = PackedStringArray()


func get_handles(category: String) -> PackedStringArray:
	match category:
		"sports":
			return sports
		"food":
			return food
		"fashion":
			return fashion
		"nature":
			return nature
		"fitness":
			return fitness
		"tech":
			return tech
		"art":
			return art
		"travel":
			return travel
		"memes":
			return memes
		"beauty":
			return beauty
		"animals":
			return animals
		"decor":
			return decor
		_:
			return PackedStringArray()
