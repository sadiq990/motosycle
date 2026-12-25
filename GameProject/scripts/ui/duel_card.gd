class_name DuelCard
extends Button
## One rival in the list: a portrait in their colors, a name, and the state of
## the duel.

const INK := Color("14232a")
const PALE := Color("f0e9db")
const NEXT := Color("f2541b")
const FADED: float = 0.62
const PADDING: float = 16.0
const CORNER: float = 16.0
const FOOTING: float = 46.0
const SMALL_TEXT: int = 22
const NAME_TEXT: int = 34
const PORTRAIT_SCALE: float = 2.5

var _rival: Rival
var _status: String = ""
var _is_next: bool = false


func _init() -> void:
	theme_type_variation = &"Card"
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	resized.connect(queue_redraw)


func setup(rival: Rival, status: String, is_open: bool, is_next: bool) -> void:
	_rival = rival
	_status = status
	_is_next = is_next and is_open
	disabled = not is_open
	focus_mode = Control.FOCUS_ALL if is_open else Control.FOCUS_NONE
	queue_redraw()


func text_fits() -> bool:
	var width: float = size.x - PADDING * 2.0
	return (get_theme_default_font().get_string_size(_rival.idea, HORIZONTAL_ALIGNMENT_LEFT, -1,
			SMALL_TEXT).x <= width
			and get_theme_font(&"font").get_string_size(_status, HORIZONTAL_ALIGNMENT_LEFT, -1,
			get_theme_font_size(&"font_size")).x <= width)


func _draw() -> void:
	if _rival == null:
		return
	var strength: float = FADED if disabled else 1.0
	var ink := Color(INK, strength)
	var width: float = size.x - PADDING * 2.0
	_draw_portrait(strength)
	draw_colored_polygon(_foot(), NEXT if _is_next else ink)
	draw_string(get_theme_font(&"font"), Vector2(PADDING, 46.0), _rival.title,
			HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_TEXT, ink)
	draw_string(get_theme_default_font(), Vector2(PADDING, 76.0), _rival.idea,
			HORIZONTAL_ALIGNMENT_LEFT, width, SMALL_TEXT, ink)
	draw_string(get_theme_font(&"font"), Vector2(PADDING, size.y - 14.0), _status,
			HORIZONTAL_ALIGNMENT_LEFT, width, get_theme_font_size(&"font_size"),
			INK if _is_next else PALE)


## Head and shoulders of the rider, rising from the foot of the card.
func _draw_portrait(strength: float) -> void:
	var paint: BikePaint = _rival.paint
	if disabled:
		# A rival who has not shown up yet is only a shadow.
		paint = BikePaint.new()
		paint.main = INK.lerp(PALE, 0.55)
		paint.shade = INK.lerp(PALE, 0.45)
	var place := Vector2(size.x - 86.0, size.y - FOOTING - 56.0)
	var body: PackedVector2Array = [Vector2(place.x - 62.0, size.y - FOOTING)]
	for i: int in 13:
		var angle: float = PI + PI * i / 12.0
		body.append(Vector2(place.x + cos(angle) * 58.0, size.y - FOOTING + sin(angle) * 42.0))
	body.append(Vector2(place.x + 62.0, size.y - FOOTING))
	draw_colored_polygon(body, Color(paint.shade, maxf(strength, 0.8)))
	draw_set_transform(place, 0.0, Vector2.ONE * PORTRAIT_SCALE * Vector2(-1.0, 1.0))
	HelmetFigure.draw(self, Transform2D.IDENTITY, paint,
			_rival.gear.helmet if _rival.gear and not disabled else RiderGear.Helmet.PEAK)
	draw_set_transform(Vector2.ZERO)


## A dark band with the rounded lower corners of the card.
func _foot() -> PackedVector2Array:
	var outline: PackedVector2Array = [Vector2(0, size.y - FOOTING), Vector2(size.x, size.y - FOOTING)]
	for i: int in 9:
		outline.append(size - Vector2.ONE * CORNER + Vector2.from_angle(PI * 0.5 * i / 8.0) * CORNER)
	for i: int in 9:
		outline.append(Vector2(CORNER, size.y - CORNER)
				+ Vector2.from_angle(PI * 0.5 + PI * 0.5 * i / 8.0) * CORNER)
	return outline
