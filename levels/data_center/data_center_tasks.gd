class_name DataCenterTasks
extends RefCounted

## Handles DataCenter shift task scheduling, worker check-in/check-on flows,
## completion callbacks, and non-adjacent shuffle ordering.

static func find_game_time_between_tasks(dc: DataCenter, target_total_time: float) -> float:
	var game_time_doing_tasks: float = 0.0
	for task in dc.rand_tasks_to_complete:
		game_time_doing_tasks += TaskManager.task_templates[task]["game_time_effect"]
	return target_total_time - game_time_doing_tasks


static func employee_clocked_in(dc: DataCenter, this_worker: Variant) -> void:
	var all_employees_clocked_in: bool = true
	for worker in dc.get_tree().get_nodes_in_group("worker"):
		if !worker.worker_identity.clocked_in:
			all_employees_clocked_in = false
			break
	if dc.workers.get_children().has(this_worker):
		var last_index := dc.workers.get_child_count() - 1
		if this_worker.get_index() < last_index:
			dc.workers.move_child(this_worker, last_index)
	if all_employees_clocked_in:
		TaskManager.complete_task("check_in_employees")
		dc.work_timer.start(dc.play_time_between_tasks / dc.instances_between_tasks)
		dc.passive_anxiety = dc.loop_passive_anxiety
		dc.office_door.locked = false


static func new_check_random_worker_task(dc: DataCenter) -> void:
	dc.worker_to_check = dc.workers_to_be_checked_on.pick_random()
	dc.workers_to_be_checked_on.erase(dc.worker_to_check)
	TaskManager.create_task_instance("check_on_employee", {
		"worker_to_check": dc.worker_to_check
	})
	dc.has_checked_floor = false


static func new_work_task(dc: DataCenter) -> void:
	TaskManager.complete_task("wait_for_instruction")
	if dc.rand_tasks_to_complete.size() > 0:
		var new_rand_task_to_complete
		if dc.game_time.y >= 14.0 and dc.rand_tasks_to_complete.has("flip_economy_lever"):
			new_rand_task_to_complete = dc.rand_tasks_to_complete.pop_at(dc.rand_tasks_to_complete.find("flip_economy_lever"))
		else:
			new_rand_task_to_complete = dc.rand_tasks_to_complete.pop_front()
		match new_rand_task_to_complete:
			"check_on_employee":
				if !dc.workers_to_be_checked_on.is_empty():
					new_check_random_worker_task(dc)
				else:
					new_work_task(dc)
			"clean_up_mess_bathroom":
				DataCenterMesses.new_bathroom_mess(dc)
			"clean_up_mess_server_room":
				DataCenterMesses.new_server_room_mess(dc)
			"clean_up_mess_worker":
				var this_worker_mess = dc.worker_messes.pop_front()
				TaskManager.create_task_instance("clean_up_mess_worker", {
					"current_floor": this_worker_mess.current_floor
				})
				DataCenterDaySetup.open_floor(dc, this_worker_mess.current_floor)
			"plunge_toilet":
				dc.toilet.clog_toilet()
			"flip_economy_lever":
				TaskManager.create_task_instance("flip_economy_lever")
				DataCenterDaySetup.open_basement(dc)
	else:
		TaskManager.create_task_instance("clock_out")


static func worker_checked(dc: DataCenter, on_task: bool) -> void:
	if !on_task:
		dc.pursuit_sentinel.pursuing_employee = dc.worker_to_check
	dc.worker_to_check = null
	TaskManager.create_task_instance("wait_for_instruction")
	TaskManager.complete_task("check_on_employee")
	dc.player.add_anxiety(-dc.player.anxiety / 3.0)
	dc.work_timer.start(dc.play_time_between_tasks / dc.instances_between_tasks)


static func task_completed(dc: DataCenter, task_instance_id: Variant, _correctly: bool = true) -> void:
	var task_instance = TaskManager.get_task_instance(task_instance_id)
	if task_instance.name == "Clock In":
		dc.clocked_in = true
		dc.clocked_in_at = dc.game_time
		if dc.office_door.open:
			dc.office_door.toggle_door()
		dc.office_door.locked = true
		dc.player.add_anxiety(-dc.player.anxiety / 3.0)
	if task_instance.name == "Watch Daily Briefing":
		dc.ready_to_check_in_employees = true
	if task_instance.name == "Return Utility Items":
		TaskManager.create_task_instance("wait_for_instruction")
		dc.player.add_anxiety(-dc.player.anxiety / 3.0)
		dc.work_timer.start(dc.play_time_between_tasks / dc.instances_between_tasks)
	if task_instance.name == "Plunge the Toilet":
		if !dc.utility_closet.check_stacks():
			TaskManager.create_task_instance("return_utility_items")
		else:
			TaskManager.create_task_instance("wait_for_instruction")
			dc.player.add_anxiety(-dc.player.anxiety / 3.0)
			dc.work_timer.start(dc.play_time_between_tasks / dc.instances_between_tasks)
	if task_instance.name == "Watch Daily Briefing" and Global.day == Global.DAYS.FRIDAY:
		dc.passive_anxiety = dc.loop_passive_anxiety
		dc.office_door.locked = false


static func shuffle_no_adjacent_duplicates(input_array: Array) -> Array:
	randomize()
	var n := input_array.size()
	if n <= 1:
		return input_array.duplicate()

	var counts := {}
	for item in input_array:
		counts[item] = counts.get(item, 0) + 1

	var max_count := 0
	for c in counts.values():
		if c > max_count:
			max_count = c
	if max_count > ceili(n / 2.0):
		var early_fallback := input_array.duplicate()
		early_fallback.shuffle()
		return early_fallback

	var values := counts.keys()
	var output: Array = []
	var attempts := 0
	var max_attempts := n * 4

	while output.size() < n and attempts < max_attempts:
		var candidates: Array = []
		for value in values:
			if counts[value] > 0 and (output.size() == 0 or output[-1] != value):
				candidates.append(value)
		if candidates.size() == 0:
			break
		var choice = candidates[randi() % candidates.size()]
		output.append(choice)
		counts[choice] -= 1
		attempts += 1

	if output.size() == n:
		return output

	var fallback := input_array.duplicate()
	fallback.shuffle()
	return fallback
