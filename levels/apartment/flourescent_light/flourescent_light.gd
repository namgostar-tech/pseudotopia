class_name FlourescentLight
extends Node3D

@warning_ignore("shadowed_global_identifier")
@export var range : float = 5.0
@export var flicker_factor : float = 1.0
@export var max_bright : float = 5.0
@export var min_bright : float = 0.0
@onready var omni_light_3d: OmniLight3D = $OmniLight3D
@onready var flourescent_light: MeshInstance3D = $FlourescentLight

var area : Area3D
var dimming : bool = false
var init_max_bright : float = 0.0
var init_min_bright : float = 0.0 
var _is_enabled : bool = false
	

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	init_max_bright = max_bright
	init_min_bright = min_bright
	disable_light()
	var parent = get_parent()
	if parent is Area3D:
		area = parent
		area.body_entered.connect(enable_light)
		area.body_exited.connect(disable_light)

func dim(duration) -> void:
	var tween = create_tween()
	dimming = true
	tween.tween_property(self, "max_bright", 0.0, duration)

func un_dim(duration) -> void:
	var tween = create_tween()
	dimming = true
	tween.tween_property(self, "max_bright", init_max_bright, duration)
	tween.tween_callback(set_dimming_false)

func set_dimming_false() -> void:
	dimming = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	proximity_light()

func proximity_light() -> void:
	if not (Global.level and Global.level.player):
		return
	var player_pos: Vector3 = Global.level.player.global_position
	var dist_sq: float = player_pos.distance_squared_to(global_position)
	var range_sq: float = range * range
	var target_light_energy: float
	if dist_sq >= range_sq:
		target_light_energy = clamp(min_bright, min_bright, max_bright)
	else:
		var player_distance: float = sqrt(dist_sq)
		target_light_energy = clamp(remap(player_distance, 0, range, max_bright, min_bright), min_bright, max_bright)
	omni_light_3d.light_energy = target_light_energy + (randf_range(-0.1, 0.1) * flicker_factor)
	if target_light_energy < 0.2 and !dimming:
		if _is_enabled or area != null:
			disable_light()
	else:
		if not _is_enabled or area != null:
			enable_light()

func area_light() -> void:
	omni_light_3d.light_energy = max_bright + randf_range(-0.1, 0.1)

func enable_light(body = null) -> void:
	if (body and body is Player) or area == null:
		if not _is_enabled:
			_is_enabled = true
			omni_light_3d.show()
			flourescent_light.material_override.backlight_enabled = true
		
func disable_light(body = null) -> void:
	if (body and body is Player)  or area == null:
		if _is_enabled or not omni_light_3d.visible:
			_is_enabled = false
			omni_light_3d.hide()
			flourescent_light.material_override.backlight_enabled = false
