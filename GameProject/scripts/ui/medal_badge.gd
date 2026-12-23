class_name MedalBadge
extends Control
## A medal with one, two, or three peaks on it, so its rank does not depend on
## telling metals apart. An empty ring means no medal yet.

const COLORS: PackedColorArray = [
	Color(0.078, 0.137, 0.165, 0.28), Color("a8734a"), Color("93a5aa"), Color("d3a02c")]
const INK := Color("14232a")
const BASE: float = 0.4

var medal: LevelData.Medal = LevelData.Medal.NONE:
	set(value):
		medal = value
		queue_redraw()


func _draw() -> void:
	var radius: float = minf(size.x, size.y) * 0.5
	var middle: Vector2 = size * 0.5
	if medal == LevelData.Medal.NONE:
		draw_arc(middle, radius - 2.0, 0.0, TAU, 48, COLORS[0], 3.0, true)
		return
	draw_circle(middle, radius, COLORS[medal], true, -1.0, true)
	var step: float = radius * 0.42
	for i: int in medal:
		var x: float = (i - (medal - 1) * 0.5) * step
		# The middle peak stands taller, so three read as a range.
		var height: float = radius * (0.95 if i * 2 == medal - 1 else 0.68)
		var foot: Vector2 = middle + Vector2(x, radius * BASE)
		draw_colored_polygon([foot + Vector2(-step * 0.72, 0), foot + Vector2(0, -height),
				foot + Vector2(step * 0.72, 0)], INK)
