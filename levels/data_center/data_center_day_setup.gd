class_name DataCenterDaySetup
extends RefCounted

## Handles daily schedule configuration, economy mode, floor gating, and
## spawning leftover messes from previously terminated workers.

static func configure_day(dc: DataCenter) -> void:
	match Global.day:
		Global.DAYS.MONDAY:
			dc.passive_anxiety = 0.00002
			dc.loop_passive_anxiety = 0.0001
			dc.game_time = Vector2(58, 7)
			dc.tuesday_sentinel.queue_free()
			dc.wednesday_sentinel.queue_free()
			dc.thursday_sentinel.queue_free()
			TaskManager.create_task_instance("clock_in")
			TaskManager.create_task_instance("daily_briefing")
			TaskManager.create_task_instance("check_in_employees")
			TaskManager.create_task_instance("wait_for_instruction")
			dc.rand_tasks_to_complete = DataCenterTasks.shuffle_no_adjacent_duplicates([
				"check_on_employee",
				"check_on_employee",
				"check_on_employee",
				"clean_up_mess_bathroom"])
			dc.order_of_elimination = [false, false, false, false, false]
			dc.instances_between_tasks = dc.rand_tasks_to_complete.size() + 1
			dc.play_time_between_tasks = 180.0
			dc.game_time_between_tasks = DataCenterTasks.find_game_time_between_tasks(dc, 60.0 * 9.0)
		Global.DAYS.TUESDAY:
			dc.passive_anxiety = 0.00002
			dc.loop_passive_anxiety = 0.00015
			dc.game_time = Vector2(58, 7)
			dc.wednesday_sentinel.queue_free()
			dc.thursday_sentinel.queue_free()
			TaskManager.create_task_instance("clock_in")
			TaskManager.create_task_instance("daily_briefing")
			TaskManager.create_task_instance("check_in_employees")
			TaskManager.create_task_instance("wait_for_instruction")
			dc.rand_tasks_to_complete = DataCenterTasks.shuffle_no_adjacent_duplicates([
				"check_on_employee",
				"check_on_employee",
				"check_on_employee",
				"check_on_employee",
				"check_on_employee",
				"clean_up_mess_server_room",
				"clean_up_mess_bathroom"
			])
			dc.rand_tasks_to_complete.append("flip_economy_lever")
			dc.order_of_elimination = [false, true, false, false, false]
			dc.instances_between_tasks = dc.rand_tasks_to_complete.size() + 1
			dc.play_time_between_tasks = 240
			dc.game_time_between_tasks = DataCenterTasks.find_game_time_between_tasks(dc, 60.0 * 9.0)
		Global.DAYS.WEDNESDAY:
			dc.passive_anxiety = 0.00002
			dc.loop_passive_anxiety = 0.0002
			dc.game_time = Vector2(58, 7)
			dc.thursday_sentinel.queue_free()
			TaskManager.create_task_instance("clock_in")
			TaskManager.create_task_instance("daily_briefing")
			TaskManager.create_task_instance("check_in_employees")
			TaskManager.create_task_instance("wait_for_instruction")
			dc.rand_tasks_to_complete = DataCenterTasks.shuffle_no_adjacent_duplicates([
				"check_on_employee",
				"check_on_employee",
				"check_on_employee",
				"check_on_employee",
				"clean_up_mess_server_room",
				"clean_up_mess_bathroom",
				"clean_up_mess_bathroom",
				"plunge_toilet"])
			dc.order_of_elimination = [false, true, true, false]
			dc.rand_tasks_to_complete.append("flip_economy_lever")
			dc.rand_tasks_to_complete.push_front("clean_up_mess_worker")
			dc.instances_between_tasks = dc.rand_tasks_to_complete.size() + 1
			dc.play_time_between_tasks = 150
			dc.game_time_between_tasks = DataCenterTasks.find_game_time_between_tasks(dc, 60.0 * 9.0)
		Global.DAYS.THURSDAY:
			dc.passive_anxiety = 0.00002
			dc.loop_passive_anxiety = 0.00025
			dc.game_time = Vector2(58, 7)
			TaskManager.create_task_instance("clock_in")
			TaskManager.create_task_instance("daily_briefing")
			TaskManager.create_task_instance("check_in_employees")
			TaskManager.create_task_instance("wait_for_instruction")
			dc.rand_tasks_to_complete = DataCenterTasks.shuffle_no_adjacent_duplicates([
				"check_on_employee",
				"check_on_employee",
				"clean_up_mess_server_room",
				"clean_up_mess_bathroom",
				"clean_up_mess_bathroom",
				"plunge_toilet",
				"plunge_toilet"])
			dc.order_of_elimination = [true, true]
			dc.rand_tasks_to_complete.append("flip_economy_lever")
			dc.rand_tasks_to_complete.push_front("clean_up_mess_worker")
			dc.rand_tasks_to_complete.push_front("clean_up_mess_worker")
			dc.instances_between_tasks = dc.rand_tasks_to_complete.size() + 1
			dc.play_time_between_tasks = 120.0
			dc.game_time_between_tasks = DataCenterTasks.find_game_time_between_tasks(dc, 60.0 * 9.0)
		Global.DAYS.FRIDAY:
			dc.passive_anxiety = 0.00002
			dc.loop_passive_anxiety = 0.0003
			dc.game_time = Vector2(58, 7)
			TaskManager.create_task_instance("clock_in")
			TaskManager.create_task_instance("daily_briefing")
			TaskManager.create_task_instance("just_hang_out")
			if !dc.player.INVENTORY_INTERFACE.has_floppy_disk():
				if dc.player.INVENTORY_INTERFACE.is_inventory_full():
					dc.player.INVENTORY_INTERFACE.drop_first_or_second_if_first_is_phone()
				dc.player.INVENTORY_INTERFACE.give(dc.floppy_disk_item, 1)
			open_basement(dc)


static func collect_active_workers_and_spawn_messes(dc: DataCenter) -> Array[Worker]:
	var active_workers: Array[Worker] = []
	for worker in dc.get_tree().get_nodes_in_group("worker"):
		if worker is Worker:
			if dc.employees_terminated.keys().has(worker.worker_identity.worker_id):
				worker.queue_free()
				if dc.employees_terminated[worker.worker_identity.worker_id][2] == Global.day:
					var new_worker_mess = dc.WORKER_MESS.duplicate().instantiate()
					new_worker_mess.current_floor = dc.employees_terminated[worker.worker_identity.worker_id][0]
					close_floor(dc, new_worker_mess.current_floor)
					dc.get_tree().root.add_child(new_worker_mess)
					new_worker_mess.global_position = dc.employees_terminated[worker.worker_identity.worker_id][1]
					new_worker_mess.global_position.y = -13.485
					new_worker_mess.global_position.z -= 1.1
					dc.worker_messes.append(new_worker_mess)
					DataCenterMesses.consume_utility_supplies(dc)
			else:
				active_workers.append(worker)
	return active_workers


static func enter_economy_mode(dc: DataCenter, _entering: Variant) -> void:
	for light: FlourescentLight in dc.get_tree().get_nodes_in_group("light"):
		light.range = light.range / 2.0
		light.max_bright = light.max_bright / 3.0
		if light.min_bright > 0:
			light.min_bright = light.min_bright / 3.0
	TaskManager.create_task_instance("wait_for_instruction")
	TaskManager.complete_task("flip_economy_lever")
	dc.player.add_anxiety(0.2)
	dc.work_timer.start(dc.play_time_between_tasks / dc.instances_between_tasks)


static func open_basement(dc: DataCenter) -> void:
	dc.floors_disabled.erase(0)
	dc.elevator.elevator_interface.clear_buttons()
	dc.elevator.elevator_interface.populate_buttons()


static func open_floor(dc: DataCenter, this_floor: Variant) -> void:
	dc.floors_disabled.erase(this_floor)
	dc.elevator.elevator_interface.clear_buttons()
	dc.elevator.elevator_interface.populate_buttons()


static func close_floor(dc: DataCenter, this_floor: Variant) -> void:
	dc.floors_disabled.append(this_floor)
	dc.elevator.elevator_interface.clear_buttons()
	dc.elevator.elevator_interface.populate_buttons()
	dc.possible_stations.erase(this_floor)
