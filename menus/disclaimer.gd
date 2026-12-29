extends Control

# --- Configure your sequence here ---
@export var fade_in_time: float = 0.6
@export var fade_out_time: float = 0.6
@export var between_labels_pause: float = 0.2
@export var next_scene: String = "res://menus/main_menu.tscn"

# You can add more items easily by appending {node: <Label>, hold: <seconds>}
@onready var steps := [
	{ "node": $DisclaimerLabel, "hold": 15.0 },
	{ "node": $GodotLabel,      "hold": 3.0  },
	{ "node": $RoshanLabel,     "hold": 3.0  },
]

# ---------------- internal state ----------------
enum Phase { IDLE, FADING_IN, HOLDING, FADING_OUT }
var _phase: int = Phase.IDLE
var _index: int = 0
var _tween: Tween
var _timer: SceneTreeTimer

func _ready() -> void:
	# start with all labels invisible
	for s in steps:
		_set_alpha(s.node, 0.0)
	# kick off the sequence
	_run_current_step()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_skip_phase()

# ---------------- sequence logic ----------------
func _run_current_step() -> void:
	if _index >= steps.size():
		get_tree().change_scene_to_file(next_scene)
		return

	var step = steps[_index]
	var node: CanvasItem = step.node

	# Ensure only this label is visible
	for i in steps.size():
		if steps[i].node != node:
			_set_alpha(steps[i].node, 0.0)

	# Fade in
	_phase = Phase.FADING_IN
	_safe_kill_tween()
	_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.tween_property(node, "modulate:a", 1.0, fade_in_time)
	_tween.finished.connect(_on_fade_in_done, CONNECT_ONE_SHOT)

func _on_fade_in_done() -> void:
	# Hold
	var step = steps[_index]
	_phase = Phase.HOLDING
	_safe_kill_timer()
	_timer = get_tree().create_timer(step.hold)
	_timer.timeout.connect(_on_hold_done, CONNECT_ONE_SHOT)

func _on_hold_done() -> void:
	# Fade out
	var node: CanvasItem = steps[_index].node
	_phase = Phase.FADING_OUT
	_safe_kill_tween()
	_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_tween.tween_property(node, "modulate:a", 0.0, fade_out_time)
	_tween.finished.connect(_on_fade_out_done, CONNECT_ONE_SHOT)

func _on_fade_out_done() -> void:
	_phase = Phase.IDLE
	_index += 1
	if between_labels_pause > 0.0:
		_safe_kill_timer()
		_timer = get_tree().create_timer(between_labels_pause)
		_timer.timeout.connect(_run_current_step, CONNECT_ONE_SHOT)
	else:
		_run_current_step()

# ---------------- skipping behavior ----------------
func _skip_phase() -> void:
	match _phase:
		Phase.FADING_IN:
			# Jump to fully visible and start HOLD
			_safe_kill_tween()
			_set_alpha(steps[_index].node, 1.0)
			_on_fade_in_done()
		Phase.HOLDING:
			# End hold immediately and start fading out
			_safe_kill_timer()
			_on_hold_done()
		Phase.FADING_OUT:
			# End fade-out immediately and move to the next label
			_safe_kill_tween()
			_set_alpha(steps[_index].node, 0.0)
			_on_fade_out_done()
		_:
			pass

# ---------------- helpers ----------------
func _set_alpha(node: CanvasItem, a: float) -> void:
	var m = node.modulate
	m.a = a
	node.modulate = m

func _safe_kill_tween() -> void:
	if is_instance_valid(_tween):
		_tween.kill()
		_tween = null

func _safe_kill_timer() -> void:
	if is_instance_valid(_timer):
		# There's no direct stop on SceneTreeTimer; just ignore it by clearing reference.
		_timer = null
