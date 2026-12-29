class_name DataCenterMesses
extends RefCounted

## Handles server room, bathroom, and worker mess spawning, utility closet
## supply depletion, and mess cleanup task updates.

static func consume_utility_supplies(dc: DataCenter) -> void:
	if dc.utility_closet.stack_of_cones.number_in_stack > 3:
		dc.utility_closet.stack_of_cones.number_in_stack -= 3
		dc.utility_closet.stack_of_cones.update_visible_meshes()
	if dc.utility_closet.stack_of_signs.number_in_stack > 3:
		dc.utility_closet.stack_of_signs.number_in_stack -= 3
		dc.utility_closet.stack_of_signs.update_visible_meshes()


static func new_server_room_mess(dc: DataCenter) -> void:
	var new_mess = dc.mess.duplicate().instantiate()
	new_mess.current_floor = dc.possible_stations.pick_random()
	dc.get_tree().root.add_child(new_mess)
	var new_position := Vector3(17.025, -13.485, -20.83)
	if randf() < 0.3:
		new_position = dc.server_work_stations_in_view.get_children().pick_random().global_position
	else:
		new_position = dc.server_work_stations_out_of_view.get_children().pick_random().global_position
	new_mess.global_position = new_position + Vector3(0.0, 0.055, -1.34)
	new_mess.global_rotation_degrees.y = 11.6
	consume_utility_supplies(dc)
	TaskManager.create_task_instance("clean_up_mess_server_room", {
		"current_floor": new_mess.current_floor
	})


static func new_bathroom_mess(dc: DataCenter) -> void:
	var new_mess = dc.mess.duplicate().instantiate()
	dc.bathroom.add_child(new_mess)
	var new_mess_transform = dc.bathroom.possible_mess_transforms.pick_random()
	new_mess.global_position = Vector3(new_mess_transform.x, new_mess_transform.y, new_mess_transform.z)
	new_mess.global_rotation_degrees.y = new_mess_transform.w
	consume_utility_supplies(dc)
	TaskManager.create_task_instance("clean_up_mess_bathroom")


static func cleaned_up_mess(dc: DataCenter, this_mess: Mess) -> void:
	if !dc.utility_closet.check_stacks() and !this_mess.worker_mess:
		TaskManager.create_task_instance("return_utility_items")
	else:
		TaskManager.create_task_instance("wait_for_instruction")
		dc.player.add_anxiety(-dc.player.anxiety / 3.0)
		dc.work_timer.start(dc.play_time_between_tasks / dc.instances_between_tasks)

	if this_mess.current_floor != 0:
		if this_mess.worker_mess:
			TaskManager.complete_task("clean_up_mess_worker")
		else:
			TaskManager.complete_task("clean_up_mess_server_room")
	elif this_mess.get_parent() is Bathroom:
		TaskManager.complete_task("clean_up_mess_bathroom")
