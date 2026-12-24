class_name LevelCard
extends Button
## One level in the list, drawn over the shape of its own track.

const INK := Color("14232a")
const PALE := Color("f0e9db")
const NEXT := Color("f2541b")
const FADED: float = 0.62
const PADDING: float = 12.0
const CORNER: float = 16.0
## Height of solid ground under the lowest part of the track.
const FOOTING: float = 52.0
const TRACK_HEIGHT: float = 62.0
const BADGE: float = 44.0
const SMALL_TEXT: int = 22
const NUMBER_TEXT: int = 40

var _number: int = 0
var _level: LevelData
var _best: float = 0.0
## Finished before the track changed, so there is a medal but no time yet.
var _is_new_shape: bool = false
var _is_next: bool = false
var _surface: PackedVector2Array = []
var _ground: Array[PackedVector2Array] = []
var _badge := MedalBadge.new()


func _init() -> void:
	theme_type_variation = &"Card"
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_badge.size = Vector2.ONE * BADGE
	add_child(_badge)
	resized.connect(_fit)


func setup(number: int, level: LevelData, progress: PlayerProgress,
		is_unlocked: bool, is_next: bool) -> void:
	_number = number
	_level = level
	_best = progress.best_time(level.id)
	_is_next = is_next and is_unlocked
	_surface = level.build_surface(80.0)
	disabled = not is_unlocked
	focus_mode = Control.FOCUS_ALL if is_unlocked else Control.FOCUS_NONE
	_is_new_shape = _best == 0.0 and progress.is_finished(level.id)
	_badge.visible = progress.is_finished(level.id)
	_badge.medal = progress.medal(level)
	_fit()


func text_fits() -> bool:
	var width: float = size.x - PADDING * 2.0
	return (get_theme_font(&"font").get_string_size(_level.title, HORIZONTAL_ALIGNMENT_LEFT, -1,
			get_theme_font_size(&"font_size")).x <= width
			and get_theme_default_font().get_string_size(_level.idea, HORIZONTAL_ALIGNMENT_LEFT, -1,
			SMALL_TEXT).x <= width)


func _fit() -> void:
	_badge.position = Vector2(size.x - PADDING - BADGE, PADDING)
	if _level == null or size.x < CORNER * 2.0:
		return
	_ground = Geometry2D.intersect_polygons(_track_outline(), _card_outline())
	queue_redraw()


## The whole track, squeezed into the lower part of the card.
func _track_outline() -> PackedVector2Array:
	var first: float = _level.start_x - 200.0
	var last: float = _level.finish_x + 200.0
	var top: float = INF
	var bottom: float = -INF
	for point: Vector2 in _surface:
		if point.x >= first and point.x <= last:
			top = minf(top, point.y)
			bottom = maxf(bottom, point.y)
	# One scale for both axes would flatten the hills; this keeps them readable.
	var tall: float = TRACK_HEIGHT / maxf(bottom - top, 200.0)
	var outline: PackedVector2Array = [Vector2(-1.0, size.y + 1.0)]
	for point: Vector2 in _surface:
		if point.x >= first and point.x <= last:
			outline.append(Vector2(remap(point.x, first, last, -1.0, size.x + 1.0),
					size.y - FOOTING - (bottom - point.y) * tall))
	outline.append(Vector2(size.x + 1.0, outline[outline.size() - 1].y))
	outline.append(Vector2(size.x + 1.0, size.y + 1.0))
	return outline


func _card_outline() -> PackedVector2Array:
	var outline: PackedVector2Array = []
	var inner := Rect2(Vector2.ZERO, size).grow(-CORNER)
	var corners: PackedVector2Array = [inner.end, Vector2(inner.position.x, inner.end.y),
			inner.position, Vector2(inner.end.x, inner.position.y)]
	for i: int in 4:
		for step: int in 9:
			outline.append(corners[i] + Vector2.from_angle((i + step / 8.0) * PI * 0.5) * CORNER)
	return outline


func _draw() -> void:
	if _level == null:
		return
	var strength: float = FADED if disabled else 1.0
	var ink := Color(INK, strength)
	for part: PackedVector2Array in _ground:
		draw_colored_polygon(part, NEXT if _is_next else ink)
	var strong: Font = get_theme_font(&"font")
	var regular: Font = get_theme_default_font()
	var width: float = size.x - PADDING * 2.0
	draw_string(strong, Vector2(PADDING, 52.0), str(_number),
			HORIZONTAL_ALIGNMENT_LEFT, -1, NUMBER_TEXT, ink)
	draw_string(strong, Vector2(PADDING, 88.0), _level.title,
			HORIZONTAL_ALIGNMENT_LEFT, width, get_theme_font_size(&"font_size"), ink)
	draw_string(regular, Vector2(PADDING, 116.0), _level.idea,
			HORIZONTAL_ALIGNMENT_LEFT, width, SMALL_TEXT, ink)
	draw_string(strong, Vector2(PADDING, size.y - PADDING), _status(), HORIZONTAL_ALIGNMENT_LEFT,
			width, get_theme_font_size(&"font_size"), INK if _is_next else PALE)


func _status() -> String:
	if disabled:
		return "Locked"
	if _best > 0.0:
		return Hud.format_time(_best)
	return "New track" if _is_new_shape else "Ride"
