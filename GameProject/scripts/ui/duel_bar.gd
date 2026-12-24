class_name DuelBar
extends Control
## The whole duel on one line: the track, both riders on it, and the distance
## between them in words.

const INK := Color("14232a")
const PALE := Color("f0e9db")
const LINE_Y: float = 14.0
const TEXT_Y: float = 52.0
const TEXT_SIZE: int = 26
## Seconds between two changes of the number, so it can be read.
const TEXT_PAUSE: float = 0.2

var rival_name: String = ""
var rival_color: Color = PALE
var my_color: Color = Color("f2541b")
var is_pale: bool = false

var _mine: float = 0.0
var _theirs: float = 0.0
var _text: String = ""
var _wait: float = 0.0


## Shares of the track from 0 to 1, and the metres the player is ahead.
func update(mine: float, theirs: float, lead: float, delta: float) -> void:
	_mine = mine
	_theirs = theirs
	_wait -= delta
	if _wait <= 0.0:
		_wait = TEXT_PAUSE
		_text = lead_text(roundi(lead))
	queue_redraw()


func lead_text(metres: int) -> String:
	if metres == 0:
		return "Side by side"
	return "%d m ahead" % metres if metres > 0 else "%s leads by %d m" % [rival_name, -metres]


func _draw() -> void:
	var ink: Color = PALE if is_pale else INK
	var edge: Color = INK if is_pale else PALE
	draw_line(Vector2(0, LINE_Y), Vector2(size.x, LINE_Y), Color(edge, 0.8), 10.0, true)
	draw_line(Vector2(0, LINE_Y), Vector2(size.x, LINE_Y), ink, 4.0, true)
	# The finish is a post with a flag, not only the end of the line.
	draw_line(Vector2(size.x, LINE_Y + 6.0), Vector2(size.x, -8.0), ink, 4.0, true)
	draw_colored_polygon([Vector2(size.x, -8.0), Vector2(size.x + 18.0, -2.0),
			Vector2(size.x, 5.0)], ink)
	# Shape tells the riders apart too: a diamond for the rival, a circle for you.
	var them := Vector2(size.x * clampf(_theirs, 0.0, 1.0), LINE_Y)
	draw_colored_polygon(_diamond(them, 15.0), ink)
	draw_colored_polygon(_diamond(them, 10.5), rival_color)
	var me := Vector2(size.x * clampf(_mine, 0.0, 1.0), LINE_Y)
	draw_circle(me, 12.0, ink, true, -1.0, true)
	draw_circle(me, 8.5, my_color, true, -1.0, true)
	var font: Font = get_theme_font(&"font", &"Button")
	draw_string_outline(font, Vector2(0, TEXT_Y), _text, HORIZONTAL_ALIGNMENT_CENTER, size.x,
			TEXT_SIZE, 8, Color(edge, 0.8))
	draw_string(font, Vector2(0, TEXT_Y), _text, HORIZONTAL_ALIGNMENT_CENTER, size.x,
			TEXT_SIZE, ink)


func _diamond(at: Vector2, radius: float) -> PackedVector2Array:
	return [at + Vector2(0, -radius), at + Vector2(radius, 0), at + Vector2(0, radius),
			at + Vector2(-radius, 0)]
