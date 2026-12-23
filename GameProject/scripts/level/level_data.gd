class_name LevelData
extends Resource
## A track described by control points, ordered left to right.

@export var title: String = ""
## Surface control points. Y points down, so hills have negative Y.
@export var points: PackedVector2Array = []
## Indices of points that stay sharp, such as ramp lips. Others are smoothed.
@export var corners: PackedInt32Array = []
@export var start_x: float = 0.0
@export var friction: float = 1.2


## Samples the smoothed surface. Tangents are limited so that the curve never
## overshoots its control points, which keeps the authored heights exact.
func build_surface(step: float = 14.0) -> PackedVector2Array:
	var surface: PackedVector2Array = []
	for i: int in points.size() - 1:
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var width: float = b.x - a.x
		var slope_a: float = _tangent(i, i)
		var slope_b: float = _tangent(i + 1, i)
		var count: int = maxi(1, ceili(width / step))
		for s: int in count:
			var t: float = float(s) / count
			# Cubic Hermite interpolation between the two control points.
			var y: float = (
					(2.0 * t * t * t - 3.0 * t * t + 1.0) * a.y
					+ (t * t * t - 2.0 * t * t + t) * width * slope_a
					+ (-2.0 * t * t * t + 3.0 * t * t) * b.y
					+ (t * t * t - t * t) * width * slope_b)
			surface.append(Vector2(a.x + width * t, y))
	surface.append(points[points.size() - 1])
	return surface


func height_at(x: float) -> float:
	var surface: PackedVector2Array = build_surface()
	for i: int in surface.size() - 1:
		if x <= surface[i + 1].x:
			var weight: float = inverse_lerp(surface[i].x, surface[i + 1].x, x)
			return lerpf(surface[i].y, surface[i + 1].y, clampf(weight, 0.0, 1.0))
	return surface[surface.size() - 1].y


## Slope at a control point, as seen from the given segment.
func _tangent(index: int, segment: int) -> float:
	if index == 0 or index == points.size() - 1 or index in corners:
		return _segment_slope(segment)
	var before: float = _segment_slope(index - 1)
	var after: float = _segment_slope(index)
	if before * after <= 0.0:
		return 0.0
	return 2.0 * before * after / (before + after)


func _segment_slope(segment: int) -> float:
	var delta: Vector2 = points[segment + 1] - points[segment]
	return delta.y / delta.x
