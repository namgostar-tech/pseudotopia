class_name AnxietyMeter
extends Control

@onready var line: Line2D = $Line2D
@onready var line2: Line2D = $Line2D/Line2D2
@onready var line3: Line2D = $Line2D/Line2D3
@onready var pointer: Line2D = $Pointer
@onready var texture_rect: TextureRect = $TextureRect
@onready var exclamation: Sprite2D = $Exclamation
@onready var point_at: Node2D = $PointAt

var time := 0.0
var points: Array[Vector2] = []
var max_width := 118  # Width of visible waveform
var speed := 50.0

# --- Timing & smoothing (stable beat) ---
@export var bpm_min := 60
@export var bpm_max := 120
@export var bpm_slew_per_sec := 60.0   # how fast BPM can change (beats/min per second)
@export var bpm_smooth := 3.0          # higher = smoother mapping from anxiety -> BPM

var bpm := 60                          # current slewed bpm used for phase advance
var target_bpm := 60                   # mapped from smoothed anxiety
var phase := 0.0                       # 0..1 across a beat (stable phase)
var smoothed_anxiety := 0.0            # low-pass filtered anxiety (for timing)

# --- UI / FX state ---
var exclamation_target_position := Vector2.ZERO
var exclamation_resting_position := Vector2.ZERO
var tween : Tween = null
var time_passed := 0.0
var flatlining := false

# --- Tuning ---
@export var anxiety := 0.0
@export var beat_width := 0.2  # Length of spike as a fraction of a beat (0.0–1.0)
@export var bump_height := 0.2
@export var line_color : Gradient
@export var overall_color : Gradient

# --- Exclamation tuning/state ---
@export var spike_threshold := 0.10        # show TEMP if anxiety jumps by this or more in a single frame
@export var high_on := 0.85                # latch ON at/above this
@export var high_off := 0.80               # latch OFF below this (hysteresis)
@export var spike_persist_time := 1.5      # seconds to keep TEMP visible after a spike
@export var show_time := 0.30              # animation time in
@export var hide_time := 0.30              # animation time out

enum ExclamState { HIDDEN, TEMP, LATCHED }
var exclam_state := ExclamState.HIDDEN
var spike_visible_until := 0.0             # absolute time (time_passed) until which TEMP stays visible
var prev_anxiety_raw := 0.0                # for spike detection

func _ready() -> void:
	exclamation_target_position = exclamation.position
	exclamation_resting_position = exclamation.position - Vector2(28, 0)
	exclamation.position = exclamation_resting_position
	exclamation.modulate = Color(1.0, 1.0, 1.0, 0.0)

	# initialize timing
	bpm = bpm_min
	target_bpm = bpm_min
	smoothed_anxiety = anxiety
	prev_anxiety_raw = anxiety

	set_process(true)

func _physics_process(delta) -> void:
	time_passed += delta
	time += delta

	# ---------- TIMING (stable) ----------
	var factor := 1.0 - pow(2.718281828, -delta * bpm_smooth)   # ~1-exp(-k*dt)
	smoothed_anxiety = lerp(smoothed_anxiety, anxiety, clamp(factor, 0.0, 1.0))

	target_bpm = int(remap(smoothed_anxiety, 0.0, 1.0, bpm_min, bpm_max))

	var max_step = bpm_slew_per_sec * delta
	bpm += clamp(target_bpm - bpm, -max_step, max_step)

	phase = fposmod(phase + (bpm / 60.0) * delta, 1.0)

	# ---------- EXCLAMATION STATE MACHINE ----------
	_update_exclamation_state(delta)

	# ---------- VISUALS ----------
	if !flatlining:
		var vis_anx := anxiety  # keep raw for snappy color/FX; switch to smoothed_anxiety for calmer visuals

		line.modulate = lerp(line.modulate, line_color.sample(vis_anx), delta * 5.0)
		pointer.modulate = lerp(pointer.modulate, line_color.sample(vis_anx), delta * 5.0)
		pointer.rotation_degrees = lerpf(pointer.rotation_degrees, remap(vis_anx, 0.0, 1.0, -211.6, 32.5), delta * 5.0)
		texture_rect.modulate = overall_color.sample(vis_anx)
		exclamation.self_modulate = lerp(exclamation.self_modulate, line_color.sample(vis_anx), delta * 5.0)

		# wobble only when in high anxiety; otherwise relax to 0
		if anxiety >= high_on:
			exclamation.rotation = deg_to_rad(6.0) * sin(time_passed * 5.0) + deg_to_rad(6.0)
		else:
			exclamation.rotation = lerpf(exclamation.rotation, 0.0, delta * 6.0)
	else:
		bpm = 0
		line.modulate = lerp(line.modulate, Color.DEEP_SKY_BLUE, delta * 5.0)
		pointer.modulate = lerp(pointer.modulate, Color.DEEP_SKY_BLUE, delta * 5.0)
		pointer.rotation_degrees = lerpf(pointer.rotation_degrees, -211.6, delta * 5.0)
		texture_rect.modulate = Color.WHITE
		_exclam_hide_immediate()

	# ---------- WAVE GENERATION FROM PHASE ----------
	var x := time * speed
	var y := get_heartbeat_waveform_from_phase(phase)

	points.append(Vector2(x, y))

	# Remove old points to simulate scrolling
	while points.size() > 1 and points[points.size() - 1].x - points[0].x > max_width:
		points.pop_front()

	# Offset to keep the wave scrolling
	var offset := points[0].x
	var shifted_points: Array[Vector2] = []
	shifted_points.resize(points.size())
	for i in points.size():
		var p := points[i]
		shifted_points[i] = Vector2(p.x - offset, p.y)

	line.points = shifted_points
	line2.points = shifted_points
	line3.points = shifted_points

# --- Exclamation state machine logic ---
func _update_exclamation_state(delta: float) -> void:
	var d_anx := anxiety - prev_anxiety_raw

	# 1) Spike detection → TEMP
	if d_anx >= spike_threshold and !flatlining:
		exclam_state = ExclamState.TEMP
		spike_visible_until = time_passed + spike_persist_time
		_exclam_show()

	# 2) High anxiety latch on/off (with hysteresis)
	if anxiety >= high_on and !flatlining:
		if exclam_state != ExclamState.LATCHED:
			exclam_state = ExclamState.LATCHED
			_exclam_show()
	elif exclam_state == ExclamState.LATCHED and anxiety < high_off:
		# Drop to TEMP if a recent spike is still within persist window; else hide.
		if time_passed < spike_visible_until:
			exclam_state = ExclamState.TEMP
		else:
			exclam_state = ExclamState.HIDDEN
			_exclam_hide()

	# 3) TEMP timeout → HIDDEN (only if not latched by high anxiety)
	if exclam_state == ExclamState.TEMP and anxiety < high_on and time_passed >= spike_visible_until:
		exclam_state = ExclamState.HIDDEN
		_exclam_hide()

	prev_anxiety_raw = anxiety

# --- Exclamation animation helpers ---
func _exclam_show() -> void:
	if tween:
		tween.kill()
		tween = null
	tween = get_tree().create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(exclamation, "position", exclamation_target_position, show_time)
	tween.parallel().tween_property(exclamation, "modulate", Color(1.0, 1.0, 1.0, 1.0), show_time)

func _exclam_hide() -> void:
	if tween:
		tween.kill()
		tween = null
	tween = get_tree().create_tween()
	tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(exclamation, "position", exclamation_resting_position, hide_time)
	tween.parallel().tween_property(exclamation, "modulate", Color(1.0, 1.0, 1.0, 0.0), hide_time)

func _exclam_hide_immediate() -> void:
	# Use during flatline; sets state and snaps out fast.
	exclam_state = ExclamState.HIDDEN
	if tween:
		tween.kill()
		tween = null
	exclamation.position = exclamation_resting_position
	exclamation.modulate = Color(1.0, 1.0, 1.0, 0.0)

# --- ECG waveform from stable phase ---
func get_heartbeat_waveform_from_phase(ph: float) -> float:
	# ph is 0..1 across a beat. Treat beat_width as fraction of the beat.
	var pulse_duration = clamp(beat_width, 0.0, 1.0)
	if ph >= pulse_duration:
		return 0.0

	var normalized_t = ph / pulse_duration  # 0..1 inside the spike window

	if normalized_t < 0.1:
		# P wave
		return -1.0 * 5.0  * sin(PI * normalized_t / 0.1) * bump_height
	elif normalized_t < 0.2:
		# Flat line between P and Q
		return 0.0
	elif normalized_t < 0.25:
		# Q wave (small dip)
		return -1.0 * -15.0 * sin(PI * (normalized_t - 0.2) / 0.05) * bump_height
	elif normalized_t < 0.35:
		# R wave (large spike)
		return -1.0 * 60.0 * sin(PI * (normalized_t - 0.25) / 0.1) * bump_height
	elif normalized_t < 0.45:
		# S wave (small dip after R)
		return -1.0 * -25.0 * sin(PI * (normalized_t - 0.35) / 0.1) * bump_height
	elif normalized_t < 0.6:
		# T wave (small broad bump)
		return -1.0 * 10.0  * sin(PI * (normalized_t - 0.45) / 0.15) * bump_height
	else:
		# Back to baseline within pulse
		return 0.0

func flatline() -> void:
	flatlining = true
