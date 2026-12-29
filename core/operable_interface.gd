class_name OperableInterface
extends Operable

@onready var interface_container: SubViewportContainer = $SubViewportContainer
@onready var sub_viewport: SubViewport = $SubViewportContainer/SubViewport

@export var interface_scale : Vector2 = Vector2.ONE
@export var expanded_interface_scale : Vector2 = Vector2.ONE
@export var offset_ratio : Vector2 = Vector2.ZERO
@export var hover_to_expand : bool = false
@export var LOOK_FROM_EXPANDED : Node3D

@export var desktop_os : DesktopOS

var modulate = 1.0
var expanded : bool = false
var is_mouse_over : bool = false
var look_from_at_start : Vector3
var in_use : bool = false

func _ready() -> void:
	super._ready()
	look_from_at_start = LOOK_FROM.global_position
	interface_container.mouse_entered.connect(on_mouse_enter)
	interface_container.mouse_exited.connect(on_mouse_exit)
	if desktop_os:
		desktop_os.workstation = self
		var tips := get_node_or_null("SubViewportContainer/TipsLookAt") as Node2D
		if tips:
			desktop_os.tips_look_at = tips
			if Global.level and Global.level.player and Global.level.player.tutorial:
				Global.level.player.tutorial.tips_look_at = tips

func _process(delta: float) -> void:
	if PLAYER.STATE_MACHINE.CURRENT_STATE is OperatingPlayerState and \
	PLAYER.STATE_MACHINE.CURRENT_STATE.is_in_position() and \
	PLAYER.STATE_MACHINE.CURRENT_STATE.operable == self:
		interface_container.mouse_filter = Control.MOUSE_FILTER_PASS
		in_use = true
	else:
		interface_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
		expanded = false
		sub_viewport.gui_release_focus()
		in_use = false
	
	if Input.is_action_just_pressed("ui_text_submit"):
		sub_viewport.gui_release_focus()
	
	if hover_to_expand:
		expanded = (is_mouse_over or \
		interface_container.get_local_mouse_position().x < 0 or \
		interface_container.get_local_mouse_position().y > 0) and !Dialogic.current_timeline
		if expanded:
			LOOK_FROM.global_position = LOOK_FROM_EXPANDED.global_position
		else:
			LOOK_FROM.global_position = look_from_at_start
	
	if expanded:
		center_interface()
	else:
		position_interface()
		

func on_mouse_enter() -> void:
	is_mouse_over = true

func on_mouse_exit() -> void:
	is_mouse_over = false

func center_interface() -> void:
	var window_size = compute_window_size()
	interface_container.scale = Vector2.ONE * (window_size.y / 648.0) * expanded_interface_scale
	interface_container.position = (Vector2(window_size) / 2.0) - ((interface_container.size / 2.0) * interface_container.scale)
	interface_container.modulate = Color(1.0, 1.0, 1.0, 0.0)

func position_interface() -> void:
	var window_size = compute_window_size()
	interface_container.scale = Vector2.ONE * (window_size.y / 648.0) * interface_scale
	interface_container.position = (Vector2(window_size) / 2.0) - ((interface_container.size / 2.0) * interface_container.scale) + (offset_ratio * Vector2(window_size).y)
	interface_container.modulate = Color(1.0, 1.0, 1.0, 0.0)

func compute_window_size() -> Variant:
	var window_size = Vector2i.ZERO
	if (DisplayServer.window_get_size() != window_size and get_tree().root.content_scale_mode == Window.CONTENT_SCALE_MODE_DISABLED)\
	or (get_viewport().content_scale_size != window_size and get_tree().root.content_scale_mode == Window.CONTENT_SCALE_MODE_VIEWPORT):
		if get_tree().root.content_scale_mode == Window.CONTENT_SCALE_MODE_DISABLED:
			window_size = DisplayServer.window_get_size()
		else:
			window_size = get_viewport().content_scale_size
	else:
		print("Error computing window size")
	return window_size

func _on_expand_button_pressed() -> void:
	expanded = !expanded
