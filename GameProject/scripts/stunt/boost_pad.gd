class_name BoostPad
extends Node2D
## A strip that speeds up a bike rolling over it, before a big ramp. The origin is
## on the ground, at the near end.

const PUSH: float = 1500.0
const TOP_SPEED: float = 980.0
const INK := Color("14232a")
const PALE := Color("f0e9db")
const ARROW: float = 60.0

var length: float = 360.0

var _time: float = 0.0
var _on_screen := VisibleOnScreenNotifier2D.new()


func _ready() -> void:
	_on_screen.rect = Rect2(-20.0, -60.0, length + 40.0, 80.0)
	add_child(_on_screen)


## Call it on every physics tick of a ride.
func advance(bike: Motorcycle, delta: float) -> void:
	var x: float = bike.rear_wheel.global_position.x - position.x
	if x < 0.0 or x > length or not bike.rear_wheel.is_grounded:
		return
	if bike.chassis.linear_velocity.x < TOP_SPEED:
		bike.push(PUSH * delta)


func _process(delta: float) -> void:
	_time += delta
	if _on_screen.is_on_screen():
		queue_redraw()


func _draw() -> void:
	draw_line(Vector2(0, 1), Vector2(length, 1), INK, 12.0)
	draw_line(Vector2(0, -3), Vector2(length, -3), PALE, 3.0)
	for i: int in floori(length / ARROW):
		var x: float = (i + 0.5) * ARROW
		# A bright wave runs in the direction of travel.
		var wave: float = 0.45 + 0.55 * maxf(sin(_time * 7.0 - i * 0.9), 0.0)
		var arrow: PackedVector2Array = [Vector2(x - 11.0, -40), Vector2(x + 9.0, -26), Vector2(x - 11.0, -12)]
		draw_polyline(arrow, INK, 11.0, true)
		draw_polyline(arrow, Color(PALE, wave), 5.0, true)
