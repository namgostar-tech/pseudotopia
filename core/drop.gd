class_name Drop
extends Interactable

var in_hand = false

@export var item : Item
@export var quantity : int = 1
@export var mesh : MeshInstance3D
@export var quantity_label : Label3D
@export var shadow : Decal

@onready var misc: AudioStreamPlayer3D = get_node_or_null("Misc")

@export var current_floor : int = 0

var previous_visibility : bool
var previous_freeze : bool
var collision_shape_prev_disabled : bool
var shadow_offset : Vector3

var previous_applied : bool = false
var _is_data_center : bool = false
var _is_world_drop : bool = true
var _last_server_floor : int = -2147483648

# --- THUD / IMPACT SETTINGS ---
var _thud_cooldown := 0.0
const THUD_COOLDOWN := 0.06                 # slightly shorter; feels snappier
@export var impulse_threshold := 2.0         # LOWER so small hits still fire
@export var impulse_full_scale := 15.0       # LOWER so typical hits reach full volume
@export var thud_min_db := -20.0              # more audible
@export var thud_max_db := -16.0              # can go a bit above 0 dB if needed
@export var pitch_jitter := 0.5             # +/- around 1.0 pitch
@export var min_speed_fallback := 1.2        # vel change fallback (m/s)

var _prev_linvel := Vector3.ZERO
var _had_contact := false                    # detect contact enter

func _ready() -> void:
	super._ready()

	# Ensure the body gathers contacts
	contact_monitor = true
	max_contacts_reported = 8

	# Audio safety: allow rapid retriggering.
	# Some Godot builds expose polyphony; if not, we can force a restart by stop()->play().
	if misc and misc.has_method("set_max_polyphony"):
		# If available, let overlapping hits play without cutting previous ones.
		misc.set_max_polyphony(8)
	# Make sure distance doesn’t cull the sound too soon (optional, tweak to taste)
	if misc and misc.has_method("set_max_distance"):
		misc.set_max_distance(50.0)

	if get_tree().root == get_parent() or (Global.level and Global.level.player and Global.level.player.HAND == get_parent()):
		add_to_group("Drops")
	update_quantity_label()
	previous_visibility = visible
	previous_freeze = freeze
	collision_shape_prev_disabled = COLLISION_SHAPE_3D.disabled
	if shadow:
		shadow_offset = shadow.position
	if current_scene is DataCenter and current_scene.server_room.player_on_floor:
		current_floor = current_scene.server_room.current_floor
	_is_data_center = current_scene is DataCenter
	_refresh_world_drop_flag()

func _notification(what: int) -> void:
	if what == NOTIFICATION_PARENTED:
		_refresh_world_drop_flag()

func _refresh_world_drop_flag() -> void:
	var parent := get_parent()
	_is_world_drop = parent != null and (parent is not ItemHolder) and (parent is not Hand)
	_last_server_floor = -2147483648

func _integrate_forces(state: PhysicsDirectBodyState3D) -> void:
	_thud_cooldown = max(_thud_cooldown - state.step, 0.0)

	var count := state.get_contact_count()
	var touching := count > 0

	var strongest := 0.0
	if touching:
		for i in range(count):
			var imp_vec: Vector3 = state.get_contact_impulse(i)
			var imp := imp_vec.length()
			if imp > strongest:
				strongest = imp

	# --- Fallbacks to improve reliability ---
	# 1) Fire once on contact enter (helps when first-frame impulses are ~0)
	var contact_enter := touching and not _had_contact

	# 2) If impulses are tiny, use a rough "speed change" cue while touching.
	#    This catches light taps where impulses don't cross threshold.
	var speed_drop = max(0.0, (_prev_linvel.length() - linear_velocity.length()))
	var speed_hit = touching and (speed_drop >= min_speed_fallback)

	# Decide if we should thud this frame
	var strong_hit := strongest > impulse_threshold
	if (contact_enter or strong_hit or speed_hit) and _thud_cooldown == 0.0:
		# Choose an intensity value for volume scaling
		var intensity = max(strongest, speed_drop)
		_play_thud_scaled(intensity)
		_thud_cooldown = THUD_COOLDOWN

	_had_contact = touching
	_prev_linvel = linear_velocity

func _play_thud_scaled(intensity: float) -> void:
	if not misc:
		return

	# Map intensity -> dB range
	var t = clamp(intensity / impulse_full_scale, 0.0, 1.0)
	var db = lerp(thud_min_db, thud_max_db, t)

	# Light pitch variety helps repeated impacts feel natural
	var p := 1.0 + randf_range(-pitch_jitter, pitch_jitter)
	misc.pitch_scale = p
	misc.volume_db = db

	# Retrigger robustly: if the player doesn't support polyphony, restart.
	# This guarantees a sound "every time", even during quick successive hits.
	if not misc.playing:
		misc.play()
	else:
		# Hard restart to ensure audibility if polyphony isn't available
		misc.stop()
		misc.play()

# Fallback signal path (kept for completeness; not used with Jolt by default)
func _on_body_entered_fallback(_body: Node) -> void:
	_play_thud_scaled(impulse_threshold)

func interact() -> void:
	super.interact()
	PLAYER.INVENTORY_INTERFACE.pick_up(self)
	PLAYER.pick_up_sound.play()

func update_quantity_label() -> void:
	if get_parent() == PLAYER.HAND:
		quantity_label.hide()
	else:
		if quantity_label:
			quantity_label.text = str(quantity)
			if quantity < 2:
				quantity_label.hide()
			else:
				quantity_label.show()

func _process(_delta) -> void:
	if shadow:
		shadow.global_position = global_position + shadow_offset
	if not (_is_data_center and _is_world_drop):
		return
	var sf: int = (current_scene as DataCenter).server_room.current_floor
	if sf == _last_server_floor:
		return
	_last_server_floor = sf
	if sf == current_floor or current_floor == 0:
		if not previous_applied:
			visible = previous_visibility
			freeze = previous_freeze
			COLLISION_SHAPE_3D.disabled = collision_shape_prev_disabled
			previous_applied = true
	else:
		if previous_applied:
			previous_visibility = visible
			previous_freeze = freeze
			collision_shape_prev_disabled = COLLISION_SHAPE_3D.disabled
			previous_applied = false
		visible = false
		freeze = true
		COLLISION_SHAPE_3D.disabled = true
