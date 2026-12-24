class_name LastLightCard
extends Button
## The way into Last Light: a low sun, and how far the player has come today.

const INK := Color("14232a")
const SUN := Color("fbdcb8")
const SKY_TOP := Color("8393a3")
const SKY_LOW := Color("dcb6a4")
const PICTURE: float = 92.0
const CORNER: float = 16.0
const SMALL_TEXT: int = 22

var _today: int = 0
var _best: int = 0


func setup(today: int, best: int) -> void:
	_today = today
	_best = best
	queue_redraw()


func _draw() -> void:
	_draw_picture()
	var place: float = PICTURE + 18.0
	var width: float = size.x - place - 12.0
	draw_string(get_theme_font(&"font"), Vector2(place, 36.0), "Last Light",
			HORIZONTAL_ALIGNMENT_LEFT, width, get_theme_font_size(&"font_size"), INK)
	var status: String = "A new track today"
	if _today > 0:
		status = "Today %d m" % _today
	elif _best > 0:
		status = "Best %d m" % _best
	draw_string(get_theme_default_font(), Vector2(place, 64.0), status,
			HORIZONTAL_ALIGNMENT_LEFT, width, SMALL_TEXT, INK)


## A sun going down behind a hill, clipped to the rounded end of the card.
func _draw_picture() -> void:
	var frame: PackedVector2Array = [Vector2(PICTURE, 0), Vector2(PICTURE, size.y)]
	for corner: Vector3 in [Vector3(CORNER, size.y - CORNER, 0.25), Vector3(CORNER, CORNER, 0.5)]:
		for i: int in 9:
			frame.append(Vector2(corner.x, corner.y)
					+ Vector2.from_angle(TAU * (corner.z + i / 32.0)) * CORNER)
	var colors: PackedColorArray = []
	for point: Vector2 in frame:
		colors.append(SKY_TOP.lerp(SKY_LOW, point.y / size.y))
	draw_polygon(frame, colors)
	draw_circle(Vector2(PICTURE * 0.6, size.y * 0.56), 17.0, SUN, true, -1.0, true)
	var hill: PackedVector2Array = [Vector2(-1, size.y + 1.0)]
	for i: int in 13:
		var x: float = PICTURE * i / 12.0
		hill.append(Vector2(x, size.y * 0.66 - sin(x * 0.045) * 9.0))
	hill.append(Vector2(PICTURE, size.y + 1.0))
	for part: PackedVector2Array in Geometry2D.intersect_polygons(hill, frame):
		draw_colored_polygon(part, INK)
