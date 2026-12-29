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

func dim(duration):
	var tween = create_tween()
	dimming = true
	tween.tween_property(self, "max_bright", 0.0, duration)

func un_dim(duration):
	var tween = create_tween()
	dimming = true
	tween.tween_property(self, "max_bright", init_max_bright, duration)
	tween.tween_callback(set_dimming_false)

func set_dimming_false():
	dimming = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	proximity_light()

func proximity_light():
	if not (Global.level and Global.level.player):
		return
	var player_distance = Global.level.player.global_position.distance_to(global_position)
	var target_light_energy = clamp(remap(player_distance, 0, range, max_bright, min_bright), min_bright, max_bright)
	omni_light_3d.light_energy = target_light_energy + (randf_range(-0.1, 0.1) * flicker_factor)
	if target_light_energy < 0.2 and !dimming:
		disable_light()
	else:
		enable_light()

func area_light():
	omni_light_3d.light_energy = max_bright + randf_range(-0.1, 0.1)

func enable_light(body = null):
	if (body and body is Player) or area == null:
		omni_light_3d.show()
		flourescent_light.material_override.backlight_enabled = true
		
func disable_light(body = null):
	if (body and body is Player)  or area == null:
		omni_light_3d.hide()
		flourescent_light.material_override.backlight_enabled = false
