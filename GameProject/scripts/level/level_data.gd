class_name LevelData
extends Resource
## A track described by control points, ordered left to right.

enum Medal { NONE, BRONZE, SILVER, GOLD }

const MEDAL_TITLES: PackedStringArray = ["No medal", "Bronze", "Silver", "Gold"]

## Names the level in the progress file. Never change it after release.
@export var id: StringName = &""
@export var title: String = ""
## The one thing this level teaches, in a few words.
@export var idea: String = ""
## Raise it when the shape changes so much that old times cannot be compared.
@export var revision: int = 1
@export var sky: SkyPalette
@export_group("Medals")
## Slowest time in seconds that still earns each medal. Zero means no medal.
@export var gold_time: float = 0.0
@export var silver_time: float = 0.0
@export var bronze_time: float = 0.0
## Gold, silver, and bronze of the shape before, for results from that time.
@export var former_medal_times: Vector3 = Vector3.ZERO
@export_group("Tips")
## Shown on the way until the level has been finished once.
@export var tip_places: PackedFloat32Array = []
@export var tip_texts: PackedStringArray = []
## The control each tip asks for, or empty. Such a tip stays until the player has
## used the control. The list may be shorter than the texts.
@export var tip_controls: PackedStringArray = []
@export_group("Track")
## Surface control points. Y points down, so hills have negative Y.
@export var points: PackedVector2Array = []
## Indices of points that stay sharp, such as ramp lips. Others are smoothed.
@export var corners: PackedInt32Array = []
@export var start_x: float = 0.0
## Ordered left to right. The first zone also covers everything before it.
@export var zones: Array[SurfaceZone] = []
@export var obstacles: Array[ObstaclePlacement] = []
## Bridges that fall behind the rider, as near end, length, and pace in px/s.
@export var bridges: PackedVector3Array = []
## Speed boards, as distance and speed in px/s.
@export var signs: PackedVector2Array = []
## Vents that throw the bike up, as distance and upward speed in px/s.
@export var vents: PackedVector2Array = []
## Lava that chases the rider, as start, length, and pace in px/s.
@export var flows: PackedVector3Array = []
## Rising hot air, as near rim, width, and upward acceleration in px/s².
@export var hot_air: PackedVector3Array = []
## Falling rocks, as landing place and how far away the bike sets them off.
@export var bombs: PackedVector2Array = []
## Trampolines, as place, upward speed in px/s, and distance to the next or zero.
@export var trampolines: PackedVector3Array = []
## Strips that speed the bike up, as near end and length.
@export var boosts: PackedVector2Array = []
## Rings in the air, worth points.
@export var rings: PackedVector2Array = []
## Wind along the track, as near end, width, and push in px/s². Negative blows
## against the rider.
@export var winds: PackedVector3Array = []
## How much snow falls, from 0 to 1. In a snowy level the bridges are sheets of
## ice, and what chases the rider is an avalanche.
@export_range(0.0, 1.0) var snow: float = 0.0
## Start and end of the volcanic stretch. No stretch if both are the same.
@export var volcano: Vector2 = Vector2.ZERO
## Place checkpoints on level ground: the bike returns upright.
@export var checkpoints: PackedFloat32Array = []
@export var finish_x: float = 0.0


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


func surface_at(x: float) -> SurfaceType:
	var current: SurfaceType = zones[0].surface
	for zone: SurfaceZone in zones:
		if x >= zone.start_x:
			current = zone.surface
	return current


func medal_time(medal: Medal) -> float:
	return [0.0, bronze_time, silver_time, gold_time][medal]


func medal_for(seconds: float) -> Medal:
	return _medal_among(seconds, Vector3(gold_time, silver_time, bronze_time))


## The medal that a time on the shape before was worth.
func former_medal_for(seconds: float) -> Medal:
	return _medal_among(seconds, former_medal_times)


## Compares whole hundredths, because that is what the player sees.
func _medal_among(seconds: float, times: Vector3) -> Medal:
	for i: int in 3:
		if roundi(seconds * 100.0) <= roundi(times[i] * 100.0):
			return [Medal.GOLD, Medal.SILVER, Medal.BRONZE][i]
	return Medal.NONE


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
