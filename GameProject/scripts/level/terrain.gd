class_name Terrain
extends Node2D
## Builds the ground for one level: one static body per stretch of surface.
## Collision and visuals use the same points, so what the player sees is
## exactly what the wheels touch.

const GROUND := Color("14232a")
const DEPTH: float = 1600.0
const WALL_HEIGHT: float = 1400.0
const WALL_WIDTH: float = 3000.0
## Detail is split up, so parts far off screen are skipped.
const DETAIL_POINTS: int = 60
## The ground is filled in columns: splitting one huge outline into triangles
## would take seconds on a long track.
const FILL_POINTS: int = 120

var surface: PackedVector2Array = []


func build(level: LevelData) -> void:
	surface = level.build_surface()
	_build_fill()
	var first: int = 0
	var type: SurfaceType = _type_of_segment(level, 0)
	for i: int in range(1, surface.size()):
		var is_last: bool = i == surface.size() - 1
		var next: SurfaceType = null if is_last else _type_of_segment(level, i)
		if next != type:
			_build_stretch(surface.slice(first, i + 1), type)
			first = i
			type = next
	_build_side_walls()


func height_at(x: float) -> float:
	var i: int = clampi(surface.bsearch(Vector2(x, -INF)), 1, surface.size() - 1)
	var weight: float = clampf(inverse_lerp(surface[i - 1].x, surface[i].x, x), 0.0, 1.0)
	return lerpf(surface[i - 1].y, surface[i].y, weight)


func angle_at(x: float) -> float:
	return Vector2(20.0, height_at(x + 10.0) - height_at(x - 10.0)).angle()


## Lowest rideable point, used to detect falling out of the level.
func lowest_y() -> float:
	var lowest: float = -INF
	for point: Vector2 in surface:
		lowest = maxf(lowest, point.y)
	return lowest


func _type_of_segment(level: LevelData, index: int) -> SurfaceType:
	return level.surface_at((surface[index].x + surface[index + 1].x) * 0.5)


func _build_stretch(points: PackedVector2Array, type: SurfaceType) -> void:
	var segments: PackedVector2Array = []
	for i: int in points.size() - 1:
		segments.append_array([points[i], points[i + 1]])
	_add_body(segments, type.friction).set_meta(&"surface", type)

	var edge := Line2D.new()
	# Offset by half the width so the top of the line is the contact surface.
	for point: Vector2 in points:
		edge.add_point(point + Vector2.DOWN * type.edge_width * 0.5)
	edge.width = type.edge_width
	edge.default_color = type.edge_color
	edge.joint_mode = Line2D.LINE_JOINT_ROUND
	add_child(edge)
	# After the edge, so cracks show on top of ice.
	for start: int in range(0, points.size() - 1, DETAIL_POINTS):
		var detail := TerrainDetail.new()
		detail.setup(self, points.slice(start, start + DETAIL_POINTS + 1), type)
		add_child(detail)


func _add_body(segments: PackedVector2Array, friction: float) -> StaticBody2D:
	var shape := ConcavePolygonShape2D.new()
	shape.segments = segments
	var collision := CollisionShape2D.new()
	collision.shape = shape
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.physics_material_override = PhysicsMaterial.new()
	body.physics_material_override.friction = friction
	body.add_child(collision)
	add_child(body)
	return body


func _build_side_walls() -> void:
	var first: Vector2 = surface[0]
	var last: Vector2 = surface[surface.size() - 1]
	_add_body([first + Vector2.UP * WALL_HEIGHT, first,
			last, last + Vector2.UP * WALL_HEIGHT], 0.2)


func _build_fill() -> void:
	var bottom: float = lowest_y() + DEPTH
	var first: Vector2 = surface[0]
	var last: Vector2 = surface[surface.size() - 1]
	for start: int in range(0, surface.size() - 1, FILL_POINTS):
		var ground: PackedVector2Array = surface.slice(start, start + FILL_POINTS + 1)
		ground.append_array([Vector2(ground[ground.size() - 1].x, bottom),
				Vector2(ground[0].x, bottom)])
		_add_fill(ground)
	_add_wall_fill(first, -WALL_WIDTH, bottom)
	_add_wall_fill(last, WALL_WIDTH, bottom)


func _add_wall_fill(corner: Vector2, width: float, bottom: float) -> void:
	var top: float = corner.y - WALL_HEIGHT
	_add_fill([Vector2(corner.x, top), Vector2(corner.x + width, top),
			Vector2(corner.x + width, bottom), Vector2(corner.x, bottom)])


func _add_fill(outline: PackedVector2Array) -> void:
	var fill := Polygon2D.new()
	fill.polygon = outline
	fill.color = GROUND
	add_child(fill)
