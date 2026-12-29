extends Application

@onready var profile_texture_rect: TextureRect = $Container/Profile/TextureRect
@onready var employee_id_lineedit: LineEdit = $Container/EmployeeID
@onready var employee_name: Label = $Container/Name
@onready var gender: Label = $Container/Gender
@onready var nationality: Label = $Container/Nationality
@onready var dob: Label = $Container/DOB
@onready var started: Label = $Container/Started
@onready var employed_or_terminated: Label = $Container/Status/EmployedOrTerminated
@onready var floor_num: Label = $Container/Station/FloorNum
@onready var station: Label = $Container/Station
@onready var clock_in: Button = $Container/ClockIn
@onready var clock_out: Button = $Container/ClockOut
@onready var on_task: Button = $Container/OnTask
@onready var off_task: Button = $Container/OffTask
@onready var active_employees: Panel = $Container/ActiveEmployees
@onready var timer: Timer = $Timer

@export var identities : Array[WorkerIdentity]
@export var empty_profile : Texture2D

var currently_selected_index = -1

var possible_stations = [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24, 25, 26, 27, 28, 29, 30, 31, 32, 33, 34, 35, 36, 37, 38, 39, 40, 41, 42, 43, 44, 45, 46, 47, 48, 49, 50]

func _ready() -> void:
	var data_center := Global.level as DataCenter
	if data_center:
		data_center.worker_terminated.connect(on_worker_terminated)
	timer.timeout.connect(populate_identity)
	var list := active_employees.get_node_or_null("VBoxContainer")
	if list:
		for child in list.get_children():
			if child.has_method("setup"):
				child.setup(self, active_employees)

func on_worker_terminated(worker_identity) -> void:
	if employee_id_lineedit.text == str(worker_identity.worker_id) and employee_id_lineedit.visible:
		populate_identity()

func populate_identity() -> Variant:
	var index : int = -1
	if employee_id_lineedit.text.is_valid_int():
		for i in range(identities.size()):
			if identities[i].worker_id == int(employee_id_lineedit.text):
				index = i
				break
	if index != -1:
		currently_selected_index = index
		profile_texture_rect.texture = identities[index].profile
		employee_name.text = identities[index].f_name + " " + identities[index].l_name
		if identities[index].gender == 0:
			gender.text = "Gender: MALE"
		else:
			gender.text = "Gender: FEMALE"
		nationality.text = "Nationality: " + identities[index].nationality.to_upper()
		dob.text = "DOB: " + identities[index].dob
		started.text = "Started: " + identities[index].started
		if identities[index].status == 0:
			employed_or_terminated.text = "EMPLOYED"
			employed_or_terminated.label_settings.font_color = Color.LIGHT_GREEN
			station.show()
			if identities[index].stationed == 0:
				var random_station = possible_stations.pick_random()
				possible_stations.erase(random_station)
				identities[index].stationed = random_station
			floor_num.text = "FLOOR " + str(identities[index].stationed)
		else:
			employed_or_terminated.text = "TERMINATED"
			employed_or_terminated.label_settings.font_color = Color.LIGHT_CORAL
			station.hide()
		var data_center := Global.level as DataCenter
		var worker_to_check = data_center.worker_to_check if data_center else null
		if worker_to_check and worker_to_check.worker_identity == identities[index]:
			clock_in.hide()
			clock_out.hide()
			on_task.show()
			off_task.show()
		else:
			on_task.hide()
			off_task.hide()
			if identities[index].clocked_in:
				clock_in.hide()
				clock_out.show()
			else:
				var this_worker = get_worker_from_identity(identities[index])
				if this_worker and this_worker.state == this_worker.STATE.WAITING_TO_CHECK_IN:
					clock_in.disabled = false
				else:
					clock_in.disabled = true
				clock_in.show()
				clock_out.hide()
		return update_workers_identity(index)
	else:
		currently_selected_index = -1
		profile_texture_rect.texture = empty_profile
		employee_name.text = "Not Found"
		gender.text = "Gender:"
		nationality.text = "Nationality: "
		dob.text = "DOB: "
		started.text = "Started: "
		station.hide()
		clock_in.hide()
		clock_out.hide()
		employed_or_terminated.text = "ENTER VALID ID"
		employed_or_terminated.label_settings.font_color = Color.LIGHT_CORAL
	return null
		
func update_workers_identity(index) -> Variant:
	for worker in get_tree().get_nodes_in_group("worker"):
			if worker.worker_identity.worker_id == identities[index].worker_id:
				worker.worker_identity = identities[index]
				return worker
	return null

func get_worker_from_identity(identity) -> Variant:
	for worker in get_tree().get_nodes_in_group("worker"):
			if worker.worker_identity.worker_id == identity.worker_id:
				return worker
	return null

func _process(delta: float) -> void:
	var data_center := Global.level as DataCenter
	if data_center and data_center.has_checked_floor:
		on_task.disabled = false
		off_task.disabled = false
	else:
		on_task.disabled = true
		off_task.disabled = true
		if desktop_os.mouse_over and Input.is_action_just_pressed("ui_accept"):
			desktop_os.warn("Please check before\nmaking your selection.")
	if Input.is_action_just_pressed("ui_accept") and desktop_os.mouse_over == null:
		desktop_os.unwarn()

func _on_clock_in_pressed() -> void:
	if currently_selected_index != -1:
		identities[currently_selected_index].clocked_in = true
		employee_id_lineedit.text = str(identities[currently_selected_index].worker_id)
		var this_worker : Worker
		for worker in get_tree().get_nodes_in_group("worker"):
			if worker.worker_identity.worker_id == identities[currently_selected_index].worker_id:
				this_worker = worker
		populate_identity()
		Dialogic.start("thanks")
		var data_center := Global.level as DataCenter
		if data_center:
			data_center.employee_clocked_in(this_worker)

func _on_employee_id_text_changed(new_text: String) -> void:
	populate_identity()

func _on_active_employees_button_pressed() -> void:
	active_employees.visible = !active_employees.visible

func _on_employee_id_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		active_employees.hide()

func _on_employee_id_focus_entered() -> void:
	employee_id_lineedit.text = ""

func _on_on_task_mouse_entered() -> void:
	desktop_os.mouse_over = on_task

func _on_off_task_mouse_entered() -> void:
	desktop_os.mouse_over = off_task

func _on_on_task_mouse_exited() -> void:
	desktop_os.mouse_over = null

func _on_off_task_mouse_exited() -> void:
	desktop_os.mouse_over = null
	
func _on_on_task_pressed() -> void:
	var data_center := Global.level as DataCenter
	var worker_to_check = data_center.worker_to_check if data_center else null
	if worker_to_check and worker_to_check.slopping:
		incorrect_choice_made()
	else:
		correct_choice_made(true)

func _on_off_task_pressed() -> void:
	var data_center := Global.level as DataCenter
	var worker_to_check = data_center.worker_to_check if data_center else null
	if worker_to_check and !worker_to_check.slopping:
		incorrect_choice_made()
	else:
		correct_choice_made(false)

func incorrect_choice_made() -> void:
	desktop_os.warn("That's incorrect.")
	if Global.level and Global.level.player:
		Global.level.player.add_anxiety(0.333)
	populate_identity()

func correct_choice_made(is_worker_on_task) -> void:
	desktop_os.warn("That's correct.")
	var data_center := Global.level as DataCenter
	if data_center:
		data_center.worker_checked(is_worker_on_task)
	populate_identity()
