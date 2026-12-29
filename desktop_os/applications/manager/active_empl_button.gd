extends Button

@onready var profile_texture_rect: TextureRect = $TextureRect
@onready var name_label: Label = $Name
@onready var id_label: Label = $ID
var manager: Control
var active_employees: Panel
var _cached_worker: Node = null
var _last_visible: int = -1
var _last_is_checked: int = -1
var _base_name: String = ""

@export var worker_identity : WorkerIdentity

func setup(p_manager: Control, p_active_employees: Panel) -> void:
	manager = p_manager
	active_employees = p_active_employees
	_refresh_base_name()

func _ready() -> void:
	_refresh_base_name()

func _refresh_base_name() -> void:
	if worker_identity:
		_base_name = worker_identity.l_name + ", " + worker_identity.f_name

func _resolve_worker() -> Node:
	if is_instance_valid(_cached_worker) and _cached_worker.worker_identity and _cached_worker.worker_identity.worker_id == worker_identity.worker_id:
		return _cached_worker
	_cached_worker = null
	for worker in get_tree().get_nodes_in_group("worker"):
		if worker.worker_identity.worker_id == worker_identity.worker_id:
			_cached_worker = worker
			break
	return _cached_worker

func _pressed() -> void:
	manager.employee_id_lineedit.text = str(worker_identity.worker_id)
	active_employees.hide()
	manager.populate_identity()

func _process(delta: float) -> void:
	if worker_identity == null:
		return
	var worker := _resolve_worker()
	var clocked_in: bool = worker != null and worker.worker_identity.clocked_in
	var vis_int := 1 if clocked_in else 0
	if vis_int != _last_visible:
		_last_visible = vis_int
		visible = clocked_in
	if clocked_in:
		var data_center := Global.level as DataCenter
		var is_checked: bool = data_center != null and data_center.worker_to_check != null and data_center.worker_to_check.worker_identity.worker_id == worker_identity.worker_id
		var chk_int := 1 if is_checked else 0
		if chk_int != _last_is_checked:
			_last_is_checked = chk_int
			if _base_name.is_empty():
				_refresh_base_name()
			name_label.text = (_base_name + " ⚠︎") if is_checked else _base_name
	
	
