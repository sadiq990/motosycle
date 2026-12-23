class_name BirdFigure
extends RefCounted
## Draws one bird from the side, flying or standing, in a single flat color.


## `wing` runs from -1 (down) to 1 (up). `span` is the length of one wing.
static func draw_flying(canvas: CanvasItem, at: Vector2, span: float, wing: float,
		direction: float, color: Color) -> void:
	var ahead := Vector2(direction * span, 0.0)
	# Triangles and quads only: a wing passes through flat shapes that no larger
	# polygon survives.
	_quad(canvas, at + ahead * 0.52, at + Vector2(0, -span * 0.1),
			at - ahead * 0.7, at + Vector2(0, span * 0.1), color)
	# Seen a little from below, so both wings show and neither ever vanishes.
	var lift := Vector2(0, -wing * span)
	_wing(canvas, at, ahead, lift * 0.55 + Vector2(-ahead.x * 0.05, -span * 0.12),
			lift * 0.95 + Vector2(-ahead.x * 0.6, -span * 0.3), color)
	_wing(canvas, at, ahead, lift * 0.45 + Vector2(ahead.x * 0.12, span * 0.16),
			lift * 0.75 + Vector2(-ahead.x * 0.15, span * 0.42), color)


## The outer half trails the inner half, which reads as a beat.
static func _wing(canvas: CanvasItem, at: Vector2, ahead: Vector2, elbow: Vector2, tip: Vector2,
		color: Color) -> void:
	_quad(canvas, at + ahead * 0.26, at + elbow + ahead * 0.16, at + elbow - ahead * 0.16,
			at - ahead * 0.16, color)
	canvas.draw_primitive([at + elbow + ahead * 0.16, at + tip, at + elbow - ahead * 0.16],
			[color, color, color], [])


## `peck` runs from 0 (head up) to 1 (beak on the ground). `at` is the feet.
static func draw_standing(canvas: CanvasItem, at: Vector2, size: float, peck: float,
		direction: float, color: Color) -> void:
	var body: Vector2 = at + Vector2(0, -size * 0.62)
	var side := Vector2(direction * size, 0.0)
	canvas.draw_line(at, body, color, 1.4)
	_quad(canvas, body + side * 0.42 + Vector2(0, -size * 0.12), body + Vector2(0, -size * 0.28),
			body - side * 0.8 + Vector2(0, size * 0.02), body + Vector2(0, size * 0.26), color)
	var head: Vector2 = body + (side * 0.5 + Vector2(0, -size * 0.42)).lerp(
			side * 0.72 + Vector2(0, size * 0.36), peck)
	canvas.draw_line(body + side * 0.25, head, color, size * 0.22)
	canvas.draw_circle(head, size * 0.19, color)
	canvas.draw_line(head, head + side * 0.36 + Vector2(0, size * 0.22 * peck), color, 1.6)


static func _quad(canvas: CanvasItem, a: Vector2, b: Vector2, c: Vector2, d: Vector2,
		color: Color) -> void:
	canvas.draw_primitive([a, b, c, d], [color, color, color, color], [])
