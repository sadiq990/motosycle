class_name AirRing
extends Node2D
## A ring in the air. Flying through it is worth points, once the bike has landed.

signal taken

const SIZE := Vector2(46, 92)
const REACH: float = 105.0
const FADE_TIME: float = 0.45
const INK := Color("14232a")
const PALE := Color("f0e9db")
const GOLD := Color("d3a02c")

var _is_taken: bool = false
var _since: float = 0.0
var _time: float = 0.0
var _on_screen := VisibleOnScreenNotifier2D.new()


func _ready() -> void:
	_on_screen.rect = Rect2(-SIZE * 2.0, SIZE * 4.0)
	add_child(_on_screen)


## Call it on every physics tick of a ride.
func advance(bike: Motorcycle) -> void:
	if (not _is_taken and not bike.is_crashed
			and bike.chassis.global_position.distance_to(position) < REACH):
		_is_taken = true
		_since = 0.0
		taken.emit()


func reset() -> void:
	_is_taken = false
	_since = 0.0


func _process(delta: float) -> void:
	_time += delta
	if _is_taken:
		_since += delta
	visible = _since < FADE_TIME
	if visible and _on_screen.is_on_screen():
		queue_redraw()


func _draw() -> void:
	var fade: float = 1.0 - _since / FADE_TIME if _is_taken else 1.0
	# It turns slowly, so its width changes and it reads as a ring from the side.
	var wide: float = SIZE.x * (0.72 + 0.28 * sin(_time * 2.2))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE * (1.0 + (1.0 - fade) * 0.7))
	var ring: PackedVector2Array = []
	for i: int in 33:
		ring.append(Vector2(cos(TAU * i / 32.0) * wide, sin(TAU * i / 32.0) * SIZE.y))
	draw_polyline(ring, Color(INK, fade), 17.0, true)
	draw_polyline(ring, Color(GOLD, fade), 10.0, true)
	draw_polyline(ring, Color(PALE, fade), 3.0, true)
	draw_set_transform(Vector2.ZERO)
