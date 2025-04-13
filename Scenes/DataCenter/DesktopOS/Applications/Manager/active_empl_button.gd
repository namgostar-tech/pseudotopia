extends Button

@onready var profile_texture_rect: TextureRect = $Profile/TextureRect
@onready var name_label: Label = $Name
@onready var id_label: Label = $ID
@onready var manager: Control = $"../../../.."
@onready var active_employees: Panel = $"../.."

@export var worker_identity : WorkerIdentity

func _pressed() -> void:
	manager.employee_id_lineedit.text = str(worker_identity.worker_id)
	active_employees.hide()
	manager.populate_identity()
