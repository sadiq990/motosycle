class_name BikeVisual
extends Node2D
## Draws the bike and rider from the physics state. It never affects physics.

const ORANGE := Color("f2541b")
const ORANGE_DARK := Color("c73f10")
const DARK := Color("1b2a30")
const METAL := Color("8fa3a4")
const WHEEL_RADIUS: float = 28.0
const SPOKES: int = 5

const _TANK: PackedVector2Array = [
	Vector2(-14, -16), Vector2(8, -24), Vector2(34, -18), Vector2(40, -4),
	Vector2(18, 2), Vector2(-10, 0)]
const _TAIL: PackedVector2Array = [
	Vector2(-60, -28), Vector2(-46, -22), Vector2(-10, -14), Vector2(-10, -4),
	Vector2(-34, -8)]
const _ENGINE: PackedVector2Array = [
	Vector2(-20, -2), Vector2(24, 0), Vector2(20, 20), Vector2(-14, 22)]

@export var bike: Motorcycle


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var to_local_space: Transform2D = global_transform.affine_inverse()
	var body: Transform2D = to_local_space * bike.chassis.global_transform
	var rear: Transform2D = to_local_space * bike.rear_wheel.global_transform
	var front: Transform2D = to_local_space * bike.front_wheel.global_transform
	var fork_top: Vector2 = body * Vector2(34, -26)

	_draw_wheel(rear)
	_draw_wheel(front)
	_line(body * Vector2(-10, 14), rear.origin, METAL, 7.0)
	_line(fork_top, front.origin, METAL, 6.0)
	_line(fork_top, fork_top.lerp(front.origin, 0.5), DARK, 9.0)

	draw_set_transform_matrix(body)
	draw_colored_polygon(_ENGINE, DARK)
	draw_colored_polygon(_TAIL, ORANGE_DARK)
	draw_colored_polygon(_TANK, ORANGE)
	_line(Vector2(34, -26), Vector2(28, -38), DARK, 5.0)
	_draw_rider(bike.rider_lean)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_wheel(wheel: Transform2D) -> void:
	draw_set_transform_matrix(wheel)
	draw_circle(Vector2.ZERO, WHEEL_RADIUS - 4.0, DARK, false, 8.0, true)
	draw_circle(Vector2.ZERO, WHEEL_RADIUS - 10.0, METAL, false, 2.0, true)
	for i: int in SPOKES:
		draw_line(Vector2.ZERO, Vector2.from_angle(TAU * i / SPOKES) * (WHEEL_RADIUS - 9.0),
				METAL, 2.0, true)
	draw_circle(Vector2.ZERO, 5.0, DARK)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_rider(lean: float) -> void:
	var hip := Vector2(-20.0 + lean * 8.0, -26.0 - absf(lean) * 3.0)
	var shoulder := Vector2(-2.0 + lean * 12.0, -56.0 + maxf(lean, 0.0) * 5.0)
	var hand := Vector2(28, -38)
	var foot := Vector2(-6, 14)
	var knee: Vector2 = _bend(hip, foot, 25.0, 25.0, -1.0)
	var elbow: Vector2 = _bend(shoulder, hand, 20.0, 20.0, 1.0)

	_line(hip, knee, DARK, 11.0)
	_line(knee, foot, DARK, 9.0)
	_line(foot, foot + Vector2(9, 1), DARK, 7.0)
	_line(hip, shoulder, ORANGE, 15.0)
	_line(shoulder, elbow, DARK, 8.0)
	_line(elbow, hand, DARK, 7.0)
	var head: Vector2 = shoulder + Vector2(6, -15)
	draw_circle(head, 11.0, ORANGE, true, -1.0, true)
	_line(head + Vector2(3, -1), head + Vector2(10, 1), DARK, 6.0)


## Two-bone joint position between two points. `side` picks the bend direction.
func _bend(from: Vector2, to: Vector2, upper: float, lower: float, side: float) -> Vector2:
	var span: float = clampf(from.distance_to(to), 0.001, upper + lower - 0.001)
	var along: float = (upper * upper - lower * lower + span * span) / (2.0 * span)
	var height: float = sqrt(maxf(upper * upper - along * along, 0.0))
	var direction: Vector2 = from.direction_to(to)
	return from + direction * along - direction.orthogonal() * height * side


## A line with round ends.
func _line(from: Vector2, to: Vector2, color: Color, width: float) -> void:
	draw_line(from, to, color, width, true)
	draw_circle(from, width * 0.5, color, true, -1.0, true)
	draw_circle(to, width * 0.5, color, true, -1.0, true)
