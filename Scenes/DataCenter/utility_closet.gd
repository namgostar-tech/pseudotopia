class_name UtilityCloset
extends DarkRoom

@onready var stack_of_cones: StackedDrops = $StackOfCones
@onready var stack_of_signs: StackedDrops = $StackOfSigns
@onready var stack_of_boxes: StackedDrops = $StackOfBoxes
@onready var stack_of_paper_towel: StackedDrops = $StackOfPaperTowel
@onready var stack_of_spray_bottles: StackedDrops = $StackOfSprayBottles

func _ready():
	stack_of_cones.stack_updated.connect(check_stacks)
	stack_of_signs.stack_updated.connect(check_stacks)
	stack_of_boxes.stack_updated.connect(check_stacks)
	stack_of_paper_towel.stack_updated.connect(check_stacks)
	stack_of_spray_bottles.stack_updated.connect(check_stacks)

func check_stacks():
	if stack_of_cones.full and \
	stack_of_signs.full and \
	stack_of_boxes.full and \
	stack_of_paper_towel.full and \
	stack_of_spray_bottles.full:
		TaskManager.mark_task_instance_completed("return_utility_items")
