class_name StockIndex
extends Node2D

const STEP_TIME := 0.16
const SCROLL_SPEED := 125.0 / 2.0
const MAX_POINTS := 120
const STEP_X := 10

@export var index_char := "A"
@export var min_delta := -5.0
@export var max_delta := 5.0
@export var start_price := 20.0
@export var min_price := 1.0
@export var max_price := 999.0
@export var price_padding := 5.0

@export var stocks: Control
@export var panel: Panel
@export var max_label: Label
@export var min_label: Label
@export var mid_label: Label
@export var balance: Label
@export var stock_balance_title: Label
@export var value_label: Label

@onready var line := $StockLine
@onready var bought_at_line: Line2D = $BoughtAtLine

var player_holds : float = 0.0
var points: Array[Vector2] = []
var time_since_last_step := 0.0
var current_price := start_price
var last_bought_at := -100.0

# Track value bounds
var min_visible_price := start_price
var max_visible_price := start_price
var _visual_dirty := true

func _ready() -> void:
	randomize()
	for i in range(MAX_POINTS):
		_add_new_point(i * STEP_X)

func _physics_process(delta) -> void:
	player_holds = stocks.player.stock_balances[index_char]
	time_since_last_step += delta

	for i in range(points.size()):
		points[i].x -= SCROLL_SPEED * delta

	if time_since_last_step >= STEP_TIME:
		time_since_last_step -= STEP_TIME
		_add_new_point(points[-1].x + STEP_X)

	while points.size() > 0 and points[0].x < -STEP_X:
		points.pop_front()

	if points.size() > MAX_POINTS:
		points = points.slice(points.size() - MAX_POINTS, points.size())

	if not is_visible_in_tree():
		_visual_dirty = true
		return

	_visual_dirty = false
	_update_price_bounds()
	_update_line_points()
	adjust_horizontal_scale()

	if panel.visible:
		balance.text = "%.2f" % player_holds
		stock_balance_title.text = " Bal. Index " + index_char + ":"
	max_label.text = "%.2f" % max_visible_price
	min_label.text = "%.2f" % min_visible_price
	mid_label.text = "%.2f" % ((max_visible_price + min_visible_price) / 2.0)
	value_label.text = "%.2f" % current_price

func add_player_holds(amount : float) -> void:
	stocks.player.stock_balances[index_char] += amount

func sub_player_holds(amount : float) -> void:
	stocks.player.stock_balances[index_char] -= amount

func set_player_holds(amount : float) -> void:
	stocks.player.stock_balances[index_char] = amount

func _add_new_point(x_position: float) -> void:
	var delta := biased_randf_range(min_delta, max_delta)
	var distance_to_min = current_price - min_price
	var distance_to_max = max_price - current_price
	if distance_to_min < price_padding:
		delta = biased_randf_range(min_delta / ((price_padding - distance_to_min) * 10 ), max_delta)
	elif distance_to_max < price_padding:
		delta = biased_randf_range(min_delta, max_delta / ((price_padding - distance_to_max) * 10))
	current_price += delta
	current_price = clamp(current_price, 0, 1000)
	var point := Vector2(x_position, current_price)
	points.append(point)

func _update_price_bounds() -> void:
	if points.is_empty():
		return
	min_visible_price = points[0].y
	max_visible_price = points[0].y
	for i in range(1, points.size()):
		var y := points[i].y
		if y < min_visible_price:
			min_visible_price = y
		if y > max_visible_price:
			max_visible_price = y

	# Keep some vertical padding
	var padding := (max_visible_price - min_visible_price) * 0.1
	min_visible_price -= padding
	max_visible_price += padding

	# Ensure at least some range
	if abs(max_visible_price - min_visible_price) < 1.0:
		max_visible_price += 1.0
		min_visible_price -= 1.0

func _update_line_points() -> void:
	var panel_rect := panel.get_rect()
	var panel_height := panel_rect.size.y

	var count := points.size()
	var new_line_points := PackedVector2Array()
	new_line_points.resize(count)
	var price_span := max_visible_price - min_visible_price
	var inv_span := (1.0 / price_span) if price_span != 0.0 else 0.0

	for i in range(count):
		var point := points[i]
		var norm_price: float = (point.y - min_visible_price) * inv_span
		var y_pixel: float = lerpf(panel_height, 0.0, norm_price)  # flip vertically
		new_line_points[i] = Vector2(point.x, y_pixel)

	position = panel_rect.position
	line.points = new_line_points
	
	if count > 0 and last_bought_at >= min_visible_price and last_bought_at <= max_visible_price:
		var norm_bought: float = (last_bought_at - min_visible_price) * inv_span
		var bought_y: float = lerpf(panel_height, 0.0, norm_bought)

		bought_at_line.clear_points()
		bought_at_line.add_point(Vector2(0, bought_y))
		bought_at_line.add_point(Vector2(points[-1].x, bought_y))
		bought_at_line.visible = true
	else:
		bought_at_line.visible = false

func adjust_horizontal_scale() -> void:
	if line.points.size() < 2:
		return
	var first_value: float = line.points[0].x
	var last_value: float = line.points[-1].x
	var horizontal_size := last_value - first_value
	if horizontal_size != 0.0:
		scale.x = ((panel.size.x - 50) / horizontal_size)

func biased_randf_range(min_val: float, max_val: float) -> float:
	var a = randf_range(min_val, max_val)
	var b = randf_range(min_val, max_val)
	var c = randf_range(min_val, max_val)
	var d = randf_range(min_val, max_val)
	var e = randf_range(min_val, max_val)
	var f = randf_range(min_val, max_val)
	var g = randf_range(min_val, max_val)
	return (a + b + c + d + e + f + g) / 7.0
