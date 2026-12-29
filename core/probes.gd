class_name ProbeCollection
extends Node3D

var probe_dict : Dictionary
var i : int = 0

@onready var reflection_probe : ReflectionProbe = $ReflectionProbe

func _ready() -> void:
	for child in get_children():
		probe_dict[child] = child.global_position
	var timer := Timer.new()
	timer.wait_time = 1.0
	timer.one_shot = false
	timer.autostart = true
	timer.timeout.connect(update_probe)
	add_child(timer)

func update_probe() -> void:
	var curr_probe : ReflectionProbe = probe_dict.keys()[i]
	var curr_position : Vector3 = probe_dict[curr_probe]
	curr_probe.global_position = curr_position + Vector3(randf_range(-0.001, 0.001), randf_range(-0.001, 0.001), randf_range(-0.001, 0.001))
	i = (i + 1) % probe_dict.keys().size()

func update_all_probes() -> void:
	for probe : ReflectionProbe in probe_dict.keys():
		var curr_position : Vector3 = probe_dict[probe]
		probe.global_position = curr_position + Vector3(randf_range(-0.001, 0.001), randf_range(-0.001, 0.001), randf_range(-0.001, 0.001))
