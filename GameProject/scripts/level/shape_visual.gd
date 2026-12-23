class_name ShapeVisual
extends Node2D
## Draws an obstacle straight from its collision shape, so looks and hits match.

## Matches the soil, so a block looks like part of the ground.
const FILL := Color("1c313a")
const EDGE := Color("2f4a50")
const WOOD := Color("6b5847")
const WOOD_DARK := Color("463a31")

@export var source: CollisionShape2D


func _draw() -> void:
	draw_set_transform_matrix(source.transform)
	var shape: Shape2D = source.shape
	if shape is ConvexPolygonShape2D:
		_draw_block((shape as ConvexPolygonShape2D).points)
	elif shape is CircleShape2D:
		var radius: float = (shape as CircleShape2D).radius
		draw_circle(Vector2.ZERO, radius, WOOD_DARK, true, -1.0, true)
		draw_circle(Vector2.ZERO, radius - 3.0, WOOD, true, -1.0, true)
		draw_arc(Vector2.ZERO, radius * 0.45, 0.4, TAU - 0.6, 20, WOOD_DARK, 2.0, true)
	elif shape is RectangleShape2D:
		var area: Vector2 = (shape as RectangleShape2D).size
		draw_rect(Rect2(area * -0.5, area), WOOD_DARK)
		draw_rect(Rect2(area * -0.5, area).grow(-3.0), WOOD)
		draw_line(area * -0.5 + Vector2(4, 4), area * 0.5 - Vector2(4, 4), WOOD_DARK, 4.0, true)


func _draw_block(points: PackedVector2Array) -> void:
	draw_colored_polygon(points, FILL)
	# Points run from bottom left over the top to bottom right.
	for i: int in range(1, points.size() - 2):
		draw_line(points[i], points[i + 1], EDGE, 6.0, true)
