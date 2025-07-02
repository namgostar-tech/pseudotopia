class_name AnxietyMeter
extends Control

@onready var line: Line2D = $Line2D
@onready var line2: Line2D = $Line2D/Line2D2
@onready var line3: Line2D = $Line2D/Line2D3
@onready var pointer: Line2D = $Pointer
@onready var texture_rect: TextureRect = $TextureRect
@onready var exclamation: Sprite2D = $Exclamation

var time := 0.0
var points := []
var max_width := 118  # Width of visible waveform
var speed := 50.0
var bpm := 60  # Beats per minute
var exclamation_target_position := Vector2.ZERO
var exclamation_resting_position := Vector2.ZERO
var previous_frame_anxiety := 0.0
var tween : Tween
var time_passed := 0.0
var flatlining := false

@export var anxiety := 0.0
@export var beat_width := 0.2  # Length of spike as a fraction of a beat (0.0–1.0)
@export var bump_height := 0.2
@export var line_color : Gradient
@export var overall_color : Gradient

func _ready():
	exclamation_target_position = exclamation.position
	exclamation_resting_position = exclamation.position - Vector2(28, 0)
	exclamation.position = exclamation_resting_position
	exclamation.modulate = Color(1.0, 1.0, 1.0, 0.0)
	set_process(true)

func _physics_process(delta):
	time_passed += delta
	time += delta
	if !flatlining:
		if anxiety - previous_frame_anxiety > 0.1 or (anxiety != previous_frame_anxiety and anxiety >= 0.85):
			show_exclamation(anxiety, true)
		elif abs(anxiety - previous_frame_anxiety) > 0.02:
			show_exclamation(anxiety, false)
		previous_frame_anxiety = anxiety
		if anxiety > 0.85:
			exclamation.rotation = deg_to_rad(6.0) * sin(time_passed * 5) + deg_to_rad(6.0)
		else:
			exclamation.rotation = lerpf(exclamation.rotation, 0.0, delta)
		bpm = int(remap(anxiety, 0, 1, 60, 120))
		line.modulate = lerp(line.modulate, line_color.sample(anxiety), delta * 5)
		pointer.modulate = lerp(pointer.modulate, line_color.sample(anxiety), delta * 5)
		pointer.rotation_degrees = lerpf(pointer.rotation_degrees, remap(anxiety, 0, 1, -211.6, 32.5), delta * 5)
		texture_rect.modulate = overall_color.sample(anxiety)
		exclamation.self_modulate = lerp(exclamation.self_modulate, line_color.sample(anxiety), delta * 5)
	else:
		bpm = 0
		line.modulate = lerp(line.modulate, Color.DEEP_SKY_BLUE, delta * 5)
		pointer.modulate = lerp(pointer.modulate, Color.DEEP_SKY_BLUE, delta * 5)
		pointer.rotation_degrees = lerpf(pointer.rotation_degrees, -211.6, delta * 5)
		texture_rect.modulate = Color.WHITE
		exclamation.hide()
		
	var x = time * speed
	var y = get_heartbeat_waveform(time)

	points.append(Vector2(x, y))

	# Remove old points to simulate scrolling
	while points.size() > 1 and points[points.size() - 1].x - points[0].x > max_width:
		points.pop_front()

	# Offset to keep the wave scrolling
	var offset = points[0].x
	var shifted_points = []
	for p in points:
		shifted_points.append(Vector2(p.x - offset, p.y))

	line.points = shifted_points
	line2.points = shifted_points
	line3.points = shifted_points

func show_exclamation(anxiety_level, alarm : bool):
	if tween:
		tween.kill()
		tween = null
	tween = get_tree().create_tween()
	if alarm:
		tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_property(exclamation, "position", exclamation_target_position, 0.3)
		tween.parallel().tween_property(exclamation, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.3)
	if anxiety_level < 0.85:
		tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.tween_interval(1.5)
		tween.tween_property(exclamation, "position", exclamation_resting_position, 0.3)
		tween.parallel().tween_property(exclamation, "modulate", Color(1.0, 1.0, 1.0, 0.0), 0.3)

func get_heartbeat_waveform(t: float) -> float:
	var beat_interval = 60.0 / bpm
	var local_t = fmod(t, beat_interval)
	var pulse_duration = beat_interval * beat_width  # Duration of one spike

	var normalized_t = local_t / pulse_duration  # 0.0 to 1.0 during pulse

	if local_t < pulse_duration:
		if normalized_t < 0.1:
			# P wave
			return -1 * 5 * sin(PI * normalized_t / 0.1) * bump_height
		elif normalized_t < 0.2:
			# Flat line between P and Q
			return 0
		elif normalized_t < 0.25:
			# Q wave (small dip)
			return -1 * -15 * sin(PI * (normalized_t - 0.2) / 0.05) * bump_height
		elif normalized_t < 0.35:
			# R wave (large spike)
			return -1 * 60 * sin(PI * (normalized_t - 0.25) / 0.1) * bump_height
		elif normalized_t < 0.45:
			# S wave (small dip after R)
			return -1 * -25 * sin(PI * (normalized_t - 0.35) / 0.1) * bump_height
		elif normalized_t < 0.6:
			# T wave (small broad bump)
			return -1 * 10 * sin(PI * (normalized_t - 0.45) / 0.15) * bump_height
		else:
			# Back to baseline
			return 0
	else:
		return 0

func flatline():
	flatlining = true
