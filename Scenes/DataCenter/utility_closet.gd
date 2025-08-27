class_name UtilityCloset
extends DarkRoom

@onready var stack_of_cones: StackedDrops = $StackOfCones
@onready var stack_of_signs: StackedDrops = $StackOfSigns
@onready var stack_of_boxes: StackedDrops = $StackOfBoxes
@onready var stack_of_paper_towel: StackedDrops = $StackOfPaperTowel
@onready var stack_of_spray_bottles: StackedDrops = $StackOfSprayBottles
@onready var data_center: DataCenter = $"../.."
@onready var utility_rack: UtilityRack = $UtilityRack

func _ready():
	super._ready()
	stack_of_cones.stack_updated.connect(check_stacks)
	stack_of_signs.stack_updated.connect(check_stacks)
	stack_of_boxes.stack_updated.connect(check_stacks)
	stack_of_paper_towel.stack_updated.connect(check_stacks)
	stack_of_spray_bottles.stack_updated.connect(check_stacks)
	utility_rack.item_put.connect(check_stacks)

func check_stacks():
	print(utility_rack.get_child_count(true))
	if stack_of_cones.full and \
	stack_of_signs.full and \
	stack_of_boxes.full and \
	stack_of_paper_towel.full and \
	stack_of_spray_bottles.full and \
	utility_rack.get_child_count(true) > 3:
		TaskManager.complete_task("return_utility_items")
		return true
	return false
