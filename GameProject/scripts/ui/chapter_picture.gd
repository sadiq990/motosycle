class_name ChapterPicture
extends Control
## The first tile of the fire chapter: a volcano, and how the chapter opens.

const INK := Color("14232a")
const PALE := Color("f0e9db")
const SKY: SkyPalette = preload("res://resources/skies/ember.tres")
const ROCK := Color("4a3b3f")
const SMALL_TEXT: int = 22
const PADDING: float = 18.0

var status: String = ""

var _time: float = 0.0


func _process(delta: float) -> void:
	_time += delta
	if is_visible_in_tree():
		queue_redraw()


func text_fits() -> bool:
	return get_theme_default_font().get_string_size(status, HORIZONTAL_ALIGNMENT_LEFT, -1,
			SMALL_TEXT).x <= size.x - PADDING * 2.0


func _draw() -> void:
	draw_polygon([Vector2.ZERO, Vector2(size.x, 0), size, Vector2(0, size.y)],
			[SKY.top, SKY.top, SKY.horizon, SKY.horizon])
	draw_set_transform(Vector2(size.x * 0.68, size.y + 10.0), 0.0, Vector2.ONE * 0.42)
	VolcanoFigure.draw(self, Vector2.ZERO, 1.0, _time, ROCK, SKY.ridges[2])
	draw_set_transform(Vector2.ZERO)
	draw_rect(Rect2(0, size.y - 46.0, size.x, 46.0), INK)
	draw_string(get_theme_font(&"font", &"Button"), Vector2(PADDING, 52.0), "Fire",
			HORIZONTAL_ALIGNMENT_LEFT, -1, 40, PALE)
	draw_string(get_theme_default_font(), Vector2(PADDING, size.y - 15.0), status,
			HORIZONTAL_ALIGNMENT_LEFT, size.x - PADDING * 2.0, SMALL_TEXT, PALE)
