extends Button

@onready var profile_texture_rect: TextureRect = $TextureRect
@onready var name_label: Label = $Name
@onready var id_label: Label = $ID
var manager: Control
var active_employees: Panel

@export var worker_identity : WorkerIdentity

func setup(p_manager: Control, p_active_employees: Panel) -> void:
	manager = p_manager
	active_employees = p_active_employees

func _pressed() -> void:
	manager.employee_id_lineedit.text = str(worker_identity.worker_id)
	active_employees.hide()
	manager.populate_identity()

func _process(delta: float) -> void:
	var clocked_in = false
	for worker in get_tree().get_nodes_in_group("worker"):
		if worker.worker_identity.worker_id == worker_identity.worker_id and worker.worker_identity.clocked_in:
			clocked_in = true
			var data_center := Global.level as DataCenter
			if data_center and data_center.worker_to_check and data_center.worker_to_check.worker_identity.worker_id == worker_identity.worker_id:
				name_label.text = worker_identity.l_name + ", " + worker_identity.f_name + " ⚠︎"
			else:
				name_label.text = worker_identity.l_name + ", " + worker_identity.f_name
	visible = clocked_in
	
	
