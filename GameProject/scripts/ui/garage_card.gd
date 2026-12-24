class_name GarageCard
extends Button
## One bike or paint to pick. A ring and a word mark the chosen one, and the
## points still needed show on what is closed.

const INK := Color("14232a")
const FADED: float = 0.62
const PADDING: float = 18.0
const SMALL_TEXT: int = 22
const HEIGHT: float = 104.0
const MODEL_WIDTH: float = 236.0
const PAINT_WIDTH: float = 104.0

var item: Resource
var is_chosen: bool = false:
	set(value):
		is_chosen = value
		queue_redraw()

var _needed: int = 0


func _init() -> void:
	theme_type_variation = &"Card"
	focus_mode = Control.FOCUS_NONE


func setup(kind: String, new_item: Resource, points: int) -> void:
	item = new_item
	name = String(item.get("id")).to_pascal_case()
	_needed = item.get("needed")
	disabled = points < _needed
	custom_minimum_size = Vector2(
			MODEL_WIDTH if kind == GarageCatalog.MODEL else PAINT_WIDTH, HEIGHT)


func _draw() -> void:
	var ink := Color(INK, FADED if disabled else 1.0)
	var strong: Font = get_theme_font(&"font")
	var regular: Font = get_theme_default_font()
	if item is BikeModel:
		var model := item as BikeModel
		draw_string(strong, Vector2(PADDING, 42.0), model.title, HORIZONTAL_ALIGNMENT_LEFT,
				-1, get_theme_font_size(&"font_size"), ink)
		draw_string(regular, Vector2(PADDING, 76.0),
				"%d points" % _needed if disabled else model.idea,
				HORIZONTAL_ALIGNMENT_LEFT, size.x - PADDING * 2.0, SMALL_TEXT, ink)
	else:
		var paint := item as BikePaint
		var middle := Vector2(size.x * 0.5, 40.0)
		draw_circle(middle, 22.0, paint.main, not disabled, -1.0 if not disabled else 6.0, true)
		draw_string(regular, Vector2(4.0, 90.0), str(_needed) if disabled else paint.title,
				HORIZONTAL_ALIGNMENT_CENTER, size.x - 8.0, SMALL_TEXT, ink)
	if is_chosen:
		draw_style_box(get_theme_stylebox(&"focus"), Rect2(Vector2.ZERO, size).grow(-6.0))
