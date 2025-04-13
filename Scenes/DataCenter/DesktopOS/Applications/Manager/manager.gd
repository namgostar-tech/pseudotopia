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
@onready var active_employees: Panel = $Container/ActiveEmployees

@export var identities : Array[WorkerIdentity]
@export var empty_profile : Texture2D

var currently_selected_index = -1

func populate_identity():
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
				identities[index].stationed = randi_range(2, 130)
			floor_num.text = "FLOOR " + str(identities[index].stationed)
		else:
			employed_or_terminated.text = "TERMINATED"
			employed_or_terminated.label_settings.font_color = Color.LIGHT_CORAL
			station.hide()
		if identities[index].clocked_in:
			clock_in.hide()
			clock_out.show()
		else:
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
		
func update_workers_identity(index):
	for worker in get_tree().get_nodes_in_group("worker"):
			if worker.worker_identity.worker_id == identities[index].worker_id:
				worker.worker_identity = identities[index]
				print("Found match")
				print(worker.worker_identity.stationed)
				return worker
				
func _on_clock_in_pressed() -> void:
	if currently_selected_index != -1:
		identities[currently_selected_index].clocked_in = true
		employee_id_lineedit.text = str(identities[currently_selected_index].worker_id)
		populate_identity()
		Dialogic.start("thanks")
		get_tree().current_scene.employee_clocked_in()

func _on_employee_id_text_changed(new_text: String) -> void:
	populate_identity()

func _on_active_employees_button_pressed() -> void:
	active_employees.visible = !active_employees.visible

func _on_employee_id_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		active_employees.hide()

func _on_employee_id_focus_entered() -> void:
	employee_id_lineedit.text = ""
