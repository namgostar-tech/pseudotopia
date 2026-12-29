extends PanelContainer

@onready var property_container = $MarginContainer/VBoxContainer

var frames_per_second : String
var _labels : Dictionary = {}
var _pending : Dictionary = {}

func _ready() -> void:
	Global.debug = self
	visible = false
	visibility_changed.connect(_on_visibility_changed)
	
func _process(delta) -> void:
	if visible:
		frames_per_second = "%.2f" % (1.0/delta)
		add_property("FPS", frames_per_second, 0)

func _input(event) -> void:
	if event.is_action_pressed("debug"):
		visible = !visible

func _on_visibility_changed() -> void:
	if not visible:
		return
	for title in _pending.keys():
		var entry: Array = _pending[title]
		_apply_property(title, entry[0], entry[1])
	_pending.clear()

func add_property(title: String, value, order) -> void:
	if not visible:
		_pending[title] = [value, order]
		return
	_apply_property(title, value, order)

func _apply_property(title: String, value, order: int) -> void:
	var target: Label = _labels.get(title)
	if not is_instance_valid(target):
		target = property_container.find_child(title, true, false) as Label
		if not target:
			target = Label.new()
			property_container.add_child(target)
			target.name = title
		_labels[title] = target
	target.text = title + ": " + str(value)
	var clamped_order: int = clampi(order, 0, max(property_container.get_child_count() - 1, 0))
	if target.get_index() != clamped_order:
		property_container.move_child(target, clamped_order)
