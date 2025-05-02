extends Button

@onready var profile_texture_rect: TextureRect = $TextureRect
@onready var name_label: Label = $Name
@onready var id_label: Label = $ID
@onready var manager: Control = $"../../../.."
@onready var active_employees: Panel = $"../.."

@export var worker_identity : WorkerIdentity

func _pressed() -> void:
	manager.employee_id_lineedit.text = str(worker_identity.worker_id)
	active_employees.hide()
	manager.populate_identity()

func _process(delta: float) -> void:
	var clocked_in = false
	for worker in get_tree().current_scene.worker_array:
		if worker.worker_identity.worker_id == worker_identity.worker_id and worker.worker_identity.clocked_in:
			clocked_in = true
	visible = clocked_in
	
	
