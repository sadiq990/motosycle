class_name Terrain
extends StaticBody2D
## Builds collision and visuals for one level. Both use the same surface
## points, so what the player sees is exactly what the wheels touch.

const GROUND := Color("14232a")
const EDGE := Color("2f4a50")
const DEPTH: float = 1600.0
const WALL_HEIGHT: float = 1400.0
const WALL_WIDTH: float = 3000.0

var surface: PackedVector2Array = []


func build(level: LevelData) -> void:
	surface = level.build_surface()
	_build_collision(level.friction)
	_build_visuals()


## Lowest rideable point, used to detect falling out of the level.
func lowest_y() -> float:
	var lowest: float = -INF
	for point: Vector2 in surface:
		lowest = maxf(lowest, point.y)
	return lowest


func _build_collision(friction: float) -> void:
	var segments: PackedVector2Array = []
	var first: Vector2 = surface[0]
	var last: Vector2 = surface[surface.size() - 1]
	segments.append_array([first + Vector2.UP * WALL_HEIGHT, first])
	for i: int in surface.size() - 1:
		segments.append_array([surface[i], surface[i + 1]])
	segments.append_array([last, last + Vector2.UP * WALL_HEIGHT])

	var shape := ConcavePolygonShape2D.new()
	shape.segments = segments
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
	physics_material_override = PhysicsMaterial.new()
	physics_material_override.friction = friction


func _build_visuals() -> void:
	var bottom: float = lowest_y() + DEPTH
	var first: Vector2 = surface[0]
	var last: Vector2 = surface[surface.size() - 1]
	var ground: PackedVector2Array = surface.duplicate()
	ground.append_array([Vector2(last.x, bottom), Vector2(first.x, bottom)])
	_add_fill(ground)
	_add_wall(first, -WALL_WIDTH, bottom)
	_add_wall(last, WALL_WIDTH, bottom)

	var edge := Line2D.new()
	# Offset by half the width so the top of the line is the contact surface.
	for point: Vector2 in surface:
		edge.add_point(point + Vector2.DOWN * 3.0)
	edge.width = 6.0
	edge.default_color = EDGE
	edge.joint_mode = Line2D.LINE_JOINT_ROUND
	add_child(edge)


func _add_wall(corner: Vector2, width: float, bottom: float) -> void:
	var top: float = corner.y - WALL_HEIGHT
	_add_fill([Vector2(corner.x, top), Vector2(corner.x + width, top),
			Vector2(corner.x + width, bottom), Vector2(corner.x, bottom)])


func _add_fill(outline: PackedVector2Array) -> void:
	var fill := Polygon2D.new()
	fill.polygon = outline
	fill.color = GROUND
	add_child(fill)
