class_name ModeCard
extends Button
## The way into Last Light or a long road: a small picture of the sky, a name,
## and one line about the player's progress.

const INK := Color("14232a")
const SUN := Color("fbdcb8")
const PICTURE: float = 74.0
const CORNER: float = 16.0
const SMALL_TEXT: int = 22
const DUSK: PackedColorArray = [Color("8393a3"), Color("dcb6a4")]
const NIGHT: PackedColorArray = [Color("1d2d3e"), Color("5a6e84")]

var _title: String = ""
var _status: String = ""
var _is_night: bool = false


func setup(title: String, status: String, is_night: bool) -> void:
	_title = title
	_status = status
	_is_night = is_night
	queue_redraw()


func _draw() -> void:
	_draw_picture()
	var place: float = PICTURE + 14.0
	var width: float = size.x - place - 8.0
	draw_string(get_theme_font(&"font"), Vector2(place, 36.0), _title,
			HORIZONTAL_ALIGNMENT_LEFT, width, get_theme_font_size(&"font_size"), INK)
	draw_string(get_theme_default_font(), Vector2(place, 64.0), _status,
			HORIZONTAL_ALIGNMENT_LEFT, width, SMALL_TEXT, INK)


## A low sun or a high moon over a hill, clipped to the rounded end of the card.
func _draw_picture() -> void:
	var frame: PackedVector2Array = [Vector2(PICTURE, 0), Vector2(PICTURE, size.y)]
	for corner: Vector3 in [Vector3(CORNER, size.y - CORNER, 0.25), Vector3(CORNER, CORNER, 0.5)]:
		for i: int in 9:
			frame.append(Vector2(corner.x, corner.y)
					+ Vector2.from_angle(TAU * (corner.z + i / 32.0)) * CORNER)
	var sky: PackedColorArray = NIGHT if _is_night else DUSK
	var colors: PackedColorArray = []
	for point: Vector2 in frame:
		colors.append(sky[0].lerp(sky[1], point.y / size.y))
	draw_polygon(frame, colors)
	if _is_night:
		draw_circle(Vector2(PICTURE * 0.58, size.y * 0.32), 12.0, Backdrop.MOON, true, -1.0, true)
		for star: Vector2 in [Vector2(14, 20), Vector2(24, 42), Vector2(62, 46), Vector2(60, 12)]:
			draw_circle(star, 1.6, Backdrop.MOON, true, -1.0, true)
	else:
		draw_circle(Vector2(PICTURE * 0.6, size.y * 0.56), 17.0, SUN, true, -1.0, true)
	var hill: PackedVector2Array = [Vector2(-1, size.y + 1.0)]
	for i: int in 13:
		var x: float = PICTURE * i / 12.0
		hill.append(Vector2(x, size.y * 0.66 - sin(x * 0.045) * 9.0))
	hill.append(Vector2(PICTURE, size.y + 1.0))
	for part: PackedVector2Array in Geometry2D.intersect_polygons(hill, frame):
		draw_colored_polygon(part, INK)
