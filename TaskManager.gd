extends Node

signal task_completed(task_instance_id, correct)
signal task_created(task_instance_id)

var task_templates : Dictionary =  {
	"wake_up": {
		"name": "Wake Up",
		"description": "Get out of bed.",
		"scene": "apartment",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 3.0,
		"game_time_effect": 0.0
	},
	"go_to_lobby": {
		"name": "Go to the Lobby",
		"description": "Find the elevator at the end of the hallway, and go to the first floor.",
		"scene": "apartment",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 120.0,
		"game_time_effect": 10.0
	},
	"go_to_cafe": {
		"name": "Go to the Cafe",
		"description": "Get in your car, open your inventory with 'tab', and equip your phone. Open the Maps app on your phone, and set the destination to Cafe Sairas.",
		"scene": "apartment",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 30.0,
		"game_time_effect": 10.0
	},
	"go_to_cafe_night": {
		"name": "Go to the Cafe",
		"description": "It's time to wind down with a friend at Cafe Sairas.",
		"scene": "data_center",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 30.0,
		"game_time_effect": 10.0
	},
	"buy_coffee": {
		"name": "Grab a Coffee",
		"description": "Order a coffee from the barista at Cafe Sairas.",
		"scene": "cafe",
		"dependencies": [],
		"required_for_travel": true,
		"estimated_time": 60.0,
		"game_time_effect": 6.0
	},
	"buy_drink": {
		"name": "Buy a Drink",
		"description": "Something to take the edge off. Order a drink from the bartender at Cafe Sairas.",
		"scene": "cafe",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 60.0,
		"game_time_effect": 6.0
	},
	"drink_coffee": {
		"name": "Drink your Coffee",
		"description": "Slam that hot cup of joe real quick before you head to work.",
		"scene": "cafe",
		"dependencies": [],
		"required_for_travel": true,
		"estimated_time": 10.0,
		"game_time_effect": 1.0
	},
	"go_to_work": {
		"name": "Go to the Data Center",
		"description": "It's time for work. Get in your car and set the destination to the Utopi Data Center.",
		"scene": "cafe",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 20.0,
		"game_time_effect": 1.0
	},
	"go_to_bed": {
		"name": "Go to Bed",
		"description": "It's time for bed. Take the elevator up to floor 33, south wing, room 07. You'll need to be completely calm to fall asleep. Use Sloppr to relax.",
		"scene": "apartment",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 120.0,
		"game_time_effect": 15.0
	},
	"clock_in": {
		"name": "Clock In",
		"description": "Find your desk, log into your computer, and clock in to work.",
		"scene": "data_center",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 45.0,
		"game_time_effect": 2.0
	},
	"clock_out": {
		"name": "Clock Out",
		"description": "That's enough for today. Clock out and log out of the computer.",
		"scene": "data_center",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 45.0,
		"game_time_effect": 2.0
	},
	"daily_briefing": {
		"name": "Watch Daily Briefing",
		"description": "Open the 'news' app on your computer to watch the CEO's daily briefing.",
		"scene": "data_center",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 180.0,
		"game_time_effect": 30.0
	},
	"check_in_employees": {
		"name": "Check in Employees",
		"description": "Check in your fellow co-workers using the 'Manager' application on your desktop.",
		"scene": "data_center",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 120.0,
		"game_time_effect": 20.0
	},
	"wait_for_instruction": {
		"name": "Wait for Further Instruction",
		"description": "Take this time to slop on 'Sloppr', relax, or explore.",
		"scene": "data_center",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 0.0,
		"game_time_effect": 0.0
	},
	"check_on_employee": {
		"name": "Check on Employee #",
		"description": "Check the cameras to see if this employee is on task or wasting time on Sloppr. (You may need to go find them if they are not visible on camera.)",
		"scene": "data_center",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 60.0,
		"game_time_effect": 5.0
	},
	"clean_up_mess_server_room": {
		"name": "Clean Up the Mess on Floor #",
		"description": "Someone made a mess. Go find it and clean it up. You'll need supplies from the janitorial closet.",
		"scene": "data_center",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 180.0,
		"game_time_effect": 30.0
	},
	"clean_up_mess_worker": {
		"name": "Clean Up the Mess on Floor #",
		"description": "An employee left a mess yesterday. Go find it and clean it up. You'll need supplies from the janitorial closet.",
		"scene": "data_center",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 180.0,
		"game_time_effect": 30.0
	},
	"clean_up_mess_bathroom": {
		"name": "Clean Up the Mess in the Bathroom",
		"description": "Someone made a mess. Go find it and clean it up. You'll need supplies from the janitorial closet.",
		"scene": "data_center",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 60.0,
		"game_time_effect": 15.0
	},
	"plunge_toilet": {
		"name": "Plunge the Toilet",
		"description": "A useless fucking nobody clogged the toilet. Go plunge their shit, won't you?",
		"scene": "data_center",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 45.0,
		"game_time_effect": 15.0
	},
	"return_utility_items": {
		"name": "Return Utility Items",
		"description": "Return everything back to it's rightful place in the utility closet.",
		"scene": "data_center",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 45.0,
		"game_time_effect": 0.0,
	},
	"flip_economy_lever": {
		"name": "Enable Economic Power Configuration",
		"description": "It's time to enable the economic power configuration for the building. Head to the basement and find the lever.",
		"scene": "data_center",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 120.0,
		"game_time_effect": 30.0
	},
	"just_hang_out": {
		"name": "Just Hang Out!",
		"description": "You've been a good boy, right? Just hang out today! No tasks. Don't do ANYTHING.",
		"scene": "data_center",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 120.0,
		"game_time_effect": 30.0
	},
	"find_logan": {
		"name": "Chat with Logan",
		"description": "Go take a seat with your old buddy in the Cafe.",
		"scene": "cafe",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 120.0,
		"game_time_effect": 30.0
	},
	"go_to_apartments": {
		"name": "Go to the Apartments",
		"description": "It's getting late. Get in your car and set the destination to the Utopi Apartments.",
		"scene": "cafe",
		"dependencies": [],
		"required_for_travel": false,
		"estimated_time": 30.0,
		"game_time_effect": 10.0
	},
}

var active_task_instances = {}
var next_instance_id = 0

func generate_unique_id():
	next_instance_id += 1
	return next_instance_id

func clear_tasks():
	active_task_instances = {}
	next_instance_id = 0

func create_task_instance(template_id, custom_data = {}):
	var first_incomplete = TaskManager.get_first_incomplete_task()
	if task_templates.has(template_id):
		var template = task_templates[template_id].duplicate()
		var instance_id = generate_unique_id()
		template.instance_id = instance_id
		template.completed = false
		template.correctly_completed = false
		for key in custom_data:
			template[key] = custom_data[key]
		active_task_instances[instance_id] = template
		print("Task instance created:", template_id, " ID: ", instance_id, " Data:", custom_data)
		if !first_incomplete:
			get_tree().current_scene.player.NOTIFICATION.task_notify()
		task_created.emit(instance_id)
		return instance_id
	else:
		printerr("Error: Task template not found: ", template_id)
		return null
		
func get_task_instance(instance_id):
	return active_task_instances.get(instance_id)

func get_active_tasks_by_template(template_id, limit_to_incomplete = false):
	var tasks = []
	for instance in active_task_instances.values():
		if instance.name == task_templates[template_id].name and (!limit_to_incomplete or (limit_to_incomplete and !instance.completed)):
			tasks.append(instance)
	return tasks

func mark_task_instance_completed(instance_id, correct = true):
	if active_task_instances.has(instance_id) and not active_task_instances[instance_id].completed:
		active_task_instances[instance_id].completed = true
		active_task_instances[instance_id].correctly_completed = correct
		emit_signal("task_completed", instance_id, correct)
		print("Task instance completed:", instance_id, " Correctly?:", correct)

func complete_task(template_id, all_instances = false, correct = true):
	var tasks = get_active_tasks_by_template(template_id, true)
	if len(tasks) > 0:
		if all_instances:
			for task in tasks:
				mark_task_instance_completed(task.instance_id, correct)
		else:
			mark_task_instance_completed(tasks[0].instance_id, correct)

func can_travel():
	for instance in active_task_instances.values():
		if instance["required_for_travel"] and !instance["completed"]:
			return false
	return true

func get_task_status(template_id):
	var num_tasks : int = 0
	var num_complete : int = 0
	if task_templates.has(template_id):
		var task_name = task_templates[template_id].name
		for instance in active_task_instances.values():
			if instance.name == task_name:
				num_tasks += 1
				if instance.completed:
					num_complete += 1
		if num_tasks > 0 and num_complete > 0:
			return float(num_complete) / float(num_tasks)
	return 0.0

func get_task_list_as_string():
	var new_string : String = ""
	for instance in active_task_instances.values():
		new_string += instance.name + " (" + str(instance.instance_id) + ") is complete?: " + str(instance.completed) + "\n"
	return new_string

func get_first_incomplete_task():
	for instance in active_task_instances:
		if !active_task_instances[instance].completed:
			return active_task_instances[instance]
	return null
