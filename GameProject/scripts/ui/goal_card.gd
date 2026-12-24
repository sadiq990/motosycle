class_name GoalCard
extends Control
## One goal: its name, the task, and a bar that fills up. A tick and a word mark
## a goal that is reached.

const INK := Color("14232a")
const PADDING: float = 18.0
const SMALL_TEXT: int = 22
const BAR: float = 8.0
const TICK: float = 32.0

var _goal: Goal
var _done: int = 0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL


func setup(goal: Goal, done: int) -> void:
	_goal = goal
	_done = done
	queue_redraw()


func is_reached() -> bool:
	return _done >= _goal.amount


func text_fits() -> bool:
	return get_theme_default_font().get_string_size(_goal.task, HORIZONTAL_ALIGNMENT_LEFT, -1,
			SMALL_TEXT).x <= size.x - PADDING * 2.0


func _draw() -> void:
	draw_style_box(get_theme_stylebox(&"normal", &"Card"), Rect2(Vector2.ZERO, size))
	var strong: Font = get_theme_font(&"font", &"Card")
	var regular: Font = get_theme_default_font()
	var width: float = size.x - PADDING * 2.0
	var text_size: int = get_theme_font_size(&"font_size", &"Card")
	draw_string(strong, Vector2(PADDING, 36.0), _goal.title, HORIZONTAL_ALIGNMENT_LEFT,
			width - TICK, text_size, INK)
	draw_string(regular, Vector2(PADDING, 64.0), _goal.task, HORIZONTAL_ALIGNMENT_LEFT,
			width, SMALL_TEXT, INK)
	var status: String = "Done" if is_reached() else "%d / %d" % [_done, _goal.amount]
	var line: float = size.y - 18.0
	draw_string(regular, Vector2(PADDING, line), status, HORIZONTAL_ALIGNMENT_LEFT, width,
			SMALL_TEXT, INK)
	if is_reached():
		_draw_tick(Vector2(size.x - PADDING - TICK * 0.5, 28.0))
		return
	var bar := Rect2(PADDING + 130.0, line - 11.0, width - 130.0, BAR)
	draw_rect(bar, Color(INK, 0.18))
	bar.size.x *= float(_done) / _goal.amount
	draw_rect(bar, INK)


func _draw_tick(middle: Vector2) -> void:
	draw_circle(middle, TICK * 0.5, INK, true, -1.0, true)
	draw_polyline([middle + Vector2(-7, 0), middle + Vector2(-2, 6), middle + Vector2(8, -6)],
			Color("f0e9db"), 3.5, true)
