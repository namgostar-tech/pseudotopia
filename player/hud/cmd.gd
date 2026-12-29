extends LineEdit

@export var items : Array[Item]

@onready var player: Player = $"../.."
@onready var primary_inventory: Inventory = $"../InventoryInterface/PrimaryInventory"

var executed_commands : Array[String]
var ex_cmd_index : int = 0

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("cmd"):
		open_cmd()
	if event.is_action_pressed("ui_text_completion_accept"):
		execute_cmd()
	if event.is_action_pressed("ui_up"):
		if len(executed_commands) > ex_cmd_index:
			text = executed_commands[ex_cmd_index]
			ex_cmd_index += 1
	if event.is_action_pressed("ui_down"):
		if ex_cmd_index > 0:
			ex_cmd_index -= 1
			text = executed_commands[ex_cmd_index]
	if event.is_action_pressed("exit"):
		exit_cmd()

func open_cmd():
	text = ""
	show()
	grab_focus()
	ex_cmd_index = 0
	get_tree().paused = true

func exit_cmd():
	text = ""
	hide()
	release_focus()
	ex_cmd_index = 0
	get_tree().paused = false

func execute_cmd():
	var cmd_text : String = text
	var cmd_array : Array = text.to_lower().trim_prefix("/").split(" ")
	var executed : bool = false
	exit_cmd()
	if !cmd_array.is_empty():
		match cmd_array[0]:
			"mouse":
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
				executed = true
			"give":
				if len(cmd_array) == 3 and cmd_array[2].is_valid_int():
					give(cmd_array[1], int(cmd_array[2]))
				else:
					give(cmd_array[1], 1)
				executed = true
			"add_anxiety":
				if len(cmd_array) == 2 and cmd_array[1].is_valid_float():
					player.add_anxiety(float(cmd_array[1]))
				executed = true
			"add_balance":
				if len(cmd_array) == 2 and cmd_array[1].is_valid_int():
					player.balance += int(cmd_array[1])
				executed = true
			"reset":
				get_tree().reload_current_scene()
				executed = true
			"open_basement":
				var data_center := Global.level as DataCenter
				if data_center:
					data_center.open_basement()
				executed = true
			"empty":
				primary_inventory.clear_inv()
				executed = true
			"create_task":
				if len(cmd_array) == 2:
					TaskManager.create_task_instance(cmd_array[1])
					executed = true
			"get_active_tasks_by_template":
				if len(cmd_array) == 2:
					print(TaskManager.get_active_tasks_by_template(cmd_array[1]))
					executed = true
			"complete_task_id":
				if len(cmd_array) == 2:
					TaskManager.mark_task_instance_completed(int(cmd_array[1]))
					executed = true
				elif len(cmd_array) == 3:
					TaskManager.mark_task_instance_completed(int(cmd_array[1]), bool(cmd_array[2]))
					executed = true
			"complete_task":
				if len(cmd_array) == 2:
					TaskManager.complete_task(cmd_array[1])
					executed = true
				elif len(cmd_array) == 3:
					TaskManager.complete_task(cmd_array[1], cmd_array[2] == "true")
					executed = true
			"get_task_status":
				if len(cmd_array) == 2:
					print(TaskManager.get_task_status(cmd_array[1]))
					executed = true
			"get_first_incomplete_task":
				print(TaskManager.get_first_incomplete_task())
				executed = true
			"set_night":
				if len(cmd_array) == 2:
					Global.night = cmd_array[1] == "true"
					executed = true
			"time_scale":
				if len(cmd_array) == 2:
					Engine.time_scale = float(cmd_array[1])
					executed = true
			"set_day":
				if len(cmd_array) == 2:
					match cmd_array[1]:
						"monday":
							Global.day = Global.DAYS.MONDAY
							executed = true
						"tuesday":
							Global.day = Global.DAYS.TUESDAY
							executed = true
						"wednesday":
							Global.day = Global.DAYS.WEDNESDAY
							executed = true
						"thursday":
							Global.day = Global.DAYS.THURSDAY
							executed = true
						"friday":
							Global.day = Global.DAYS.FRIDAY
							executed = true
						"saturday":
							Global.day = Global.DAYS.SATURDAY
							executed = true
						"sunday":
							Global.day = Global.DAYS.SUNDAY
							executed = true
	if executed and ((len(executed_commands) > 0 and executed_commands[0] != cmd_text) or len(executed_commands) == 0):
		executed_commands.push_front(cmd_text)

func give(item_name, quantity):
	for item in items:
		if item.title.to_lower().replace(" ", "_") == item_name:
			player.INVENTORY_INTERFACE.give(item, quantity)
			print("Gave player " + str(quantity) + " " + item_name)
