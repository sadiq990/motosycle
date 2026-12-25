class_name TerrainDetail
extends Node2D
## Decoration for one stretch of ground: grass on rock, stones in gravel, and
## cracks in ice. Everything stays small and dark, so it never looks rideable.

const SOIL := Color("1c313a")
const GRASS := Color("2f4a50")
const WATER := Color("3d6470")
const LAVA := Color("c8492a")
const CRUST := Color("4a2622")
const WATER_DEPTH: float = 76.0
const SPACING: float = 26.0
const SOIL_DEPTH: float = 58.0

var _terrain: Terrain
var _points: PackedVector2Array
var _type: SurfaceType


func setup(terrain: Terrain, points: PackedVector2Array, type: SurfaceType) -> void:
	_terrain = terrain
	_points = points
	_type = type


func _draw() -> void:
	if _type.is_deadly:
		if _type.is_hot:
			_draw_lava()
		else:
			_draw_water()
		return
	_draw_soil()
	var x: float = _points[0].x + SPACING
	while x < _points[_points.size() - 1].x - SPACING:
		# Steady per position, so the ground looks the same on every visit.
		var random: float = _noise(x)
		if _type.has_pebbles:
			_draw_pebble(x, random)
		elif _type.is_slick:
			_draw_crack(x, random)
		elif _type.is_hot:
			_draw_ember(x, random)
		elif _type.is_snow:
			_draw_drift(x, random)
		elif random > 0.52:
			_draw_grass(x, random)
		x += SPACING


## Deep color and ripples, so water is never taken for ice.
func _draw_water() -> void:
	var first: Vector2 = _points[0]
	var width: float = _points[_points.size() - 1].x - first.x
	draw_rect(Rect2(first + Vector2.DOWN * (_type.edge_width - 1.0),
			Vector2(width, WATER_DEPTH)), WATER)
	for row: int in 3:
		var x: float = 16.0 + row * 22.0
		while x < width - 40.0:
			var left: Vector2 = first + Vector2(x, 24.0 + row * 18.0)
			draw_polyline([left, left + Vector2(8, -4), left + Vector2(16, 0),
					left + Vector2(24, -4)], Color(_type.edge_color, 0.6 - row * 0.15), 2.0, true)
			x += 64.0


## Dark crust with bright gaps, so lava differs from water in shape too.
func _draw_lava() -> void:
	var first: Vector2 = _points[0]
	var width: float = _points[_points.size() - 1].x - first.x
	draw_rect(Rect2(first + Vector2.DOWN * (_type.edge_width - 1.0),
			Vector2(width, WATER_DEPTH)), LAVA)
	var glow: PackedColorArray = [Color(LAVA, 0.32), Color(LAVA, 0.32), Color(LAVA, 0.0), Color(LAVA, 0.0)]
	draw_polygon([first, first + Vector2(width, 0), first + Vector2(width, -170),
			first + Vector2(0, -170)], glow)
	for row: int in 3:
		var x: float = 10.0 + row * 24.0
		while x < width - 50.0:
			var random: float = _noise(first.x + x + row * 7.0)
			var left: Vector2 = first + Vector2(x, 20.0 + row * 20.0)
			draw_colored_polygon([left, left + Vector2(10, -6), left + Vector2(26 + random * 14.0, -5),
					left + Vector2(38 + random * 12.0, 1), left + Vector2(20, 7)], CRUST)
			x += 62.0 + random * 16.0


## A glowing crack below the surface.
func _draw_ember(x: float, random: float) -> void:
	if random < 0.55:
		return
	var top := Vector2(x, _terrain.height_at(x) + 12.0 + random * 10.0)
	draw_polyline([top, top + Vector2(7, 5), top + Vector2(5, 13), top + Vector2(14, 19)],
			Color(LAVA, 0.4 + 0.5 * random), 2.5, true)


## A lighter band under the surface, with an uneven lower edge.
func _draw_soil() -> void:
	for i: int in _points.size() - 1:
		var a: Vector2 = _points[i]
		var b: Vector2 = _points[i + 1]
		if b.x - a.x < 2.0:
			continue
		var top: Vector2 = Vector2.DOWN * (_type.edge_width - 1.0)
		draw_colored_polygon([a + top, b + top, b + Vector2.DOWN * _soil_depth(b.x),
				a + Vector2.DOWN * _soil_depth(a.x)], SOIL)


func _soil_depth(x: float) -> float:
	return SOIL_DEPTH + sin(x * 0.011) * 14.0 + sin(x * 0.037) * 6.0


func _draw_pebble(x: float, random: float) -> void:
	draw_circle(Vector2(x, _terrain.height_at(x) + 12.0 + random * 22.0), 2.5 + random * 2.5,
			_type.edge_color.darkened(0.25), true, -1.0, true)


func _draw_crack(x: float, random: float) -> void:
	if random < 0.6:
		return
	var top := Vector2(x, _terrain.height_at(x) + 2.0)
	var bend: Vector2 = top + Vector2((random - 0.8) * 30.0, 7.0)
	draw_polyline([top, bend, bend + Vector2((0.8 - random) * 40.0, 6.0)],
			Color("9dbcc1"), 1.5, true)


## The lower edge of the snow hangs in uneven tongues.
func _draw_drift(x: float, random: float) -> void:
	var top := Vector2(x, _terrain.height_at(x) + _type.edge_width * 0.5)
	var half: float = 12.0 + random * 10.0
	draw_primitive([top + Vector2(-half, 0), top + Vector2(half, 0),
			top + Vector2(random * 8.0 - 4.0, 12.0 + random * 12.0)],
			[_type.edge_color, _type.edge_color, _type.edge_color], [])


func _draw_grass(x: float, random: float) -> void:
	var angle: float = _terrain.angle_at(x)
	if absf(angle) > 0.6:
		return
	var root := Vector2(x, _terrain.height_at(x) + 2.0)
	for blade: float in [-1.0, 0.0, 1.0]:
		var tip := Vector2(blade * 6.0 + random * 4.0, -7.0 - random * 9.0 + absf(blade) * 4.0)
		# One triangle needs no triangulation, which can fail on slivers.
		draw_primitive([root + Vector2(blade * 3.0 - 1.8, 0),
				root + tip, root + Vector2(blade * 3.0 + 1.8, 0)], [GRASS, GRASS, GRASS], [])


func _noise(x: float) -> float:
	return fposmod(sin(x * 12.9898) * 43758.5453, 1.0)
