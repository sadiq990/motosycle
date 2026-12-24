class_name ChapterButton
extends Button
## A tall, narrow button beside the level cards that turns to the other chapter.

const INK := Color("14232a")

@export var numbers: String = ""
@export var points_left: bool = false


func _init() -> void:
	theme_type_variation = &"Card"
	focus_mode = Control.FOCUS_NONE


func _draw() -> void:
	var middle: Vector2 = size * 0.5
	var way: float = -1.0 if points_left else 1.0
	draw_polyline([middle + Vector2(-9.0 * way, -46), middle + Vector2(9.0 * way, -28),
			middle + Vector2(-9.0 * way, -10)], INK, 6.0, true)
	draw_string(get_theme_font(&"font"), Vector2(0, middle.y + 32.0), numbers,
			HORIZONTAL_ALIGNMENT_CENTER, size.x, get_theme_font_size(&"font_size"), INK)
