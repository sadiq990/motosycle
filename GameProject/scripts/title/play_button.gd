class_name PlayButton
extends Button
## The largest button in the game: an arrow, "Play", and what it starts.

const INK := Color("14232a")
const PLAY_SIZE: int = 56
const SMALL_TEXT: int = 24
const TEXT_LEFT: float = 124.0
const PADDING: float = 20.0

## What a tap starts, such as a level.
var target: String = "":
	set(value):
		target = value
		queue_redraw()


func text_fits() -> bool:
	return get_theme_default_font().get_string_size(target, HORIZONTAL_ALIGNMENT_LEFT, -1,
			SMALL_TEXT).x <= size.x - TEXT_LEFT - PADDING


func _draw() -> void:
	var middle := Vector2(66.0, size.y * 0.5)
	draw_circle(middle, 36.0, INK, true, -1.0, true)
	draw_colored_polygon([middle + Vector2(-10, -17), middle + Vector2(19, 0),
			middle + Vector2(-10, 17)], get_theme_stylebox(&"normal").get(&"bg_color"))
	draw_string(get_theme_font(&"font"), Vector2(TEXT_LEFT, size.y * 0.5 + 8.0), "Play",
			HORIZONTAL_ALIGNMENT_LEFT, -1, PLAY_SIZE, INK)
	draw_string(get_theme_default_font(), Vector2(TEXT_LEFT, size.y * 0.5 + 40.0), target,
			HORIZONTAL_ALIGNMENT_LEFT, size.x - TEXT_LEFT - PADDING, SMALL_TEXT, INK)
