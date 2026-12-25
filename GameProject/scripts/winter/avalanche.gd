class_name Avalanche
extends LavaFlow
## Snow that chases the rider. Unlike lava it follows the ground: it gains on the
## way down and loses on the way up, so a climb is a place to breathe.

## Share of its pace that it gains or loses on a slope of one to one.
const SLOPE_GAIN: float = 0.55
const PUFF_STEP: float = 46.0
const SNOW := Color("f4f8f8")
const SHADE := Color("c3d5da")


func _init() -> void:
	# Close enough to be seen, because it gives way on the first climb.
	head_start = 520.0


func _pace_now() -> float:
	var slope: float = (terrain.height_at(front + 60.0) - terrain.height_at(front - 60.0)) / 120.0
	return pace * (1.0 + clampf(slope, -0.6, 0.6) * SLOPE_GAIN)


func _draw() -> void:
	if is_nan(front):
		return
	var is_still: bool = front >= end_x
	# Clouds of snow roll at the front and get lower behind it.
	for layer: int in 2:
		var x: float = floorf((front - SHOWN) / PUFF_STEP) * PUFF_STEP
		while x < front:
			var behind: float = front - x
			var random: float = fposmod(sin(x * 12.9898) * 43758.5453, 1.0)
			var size: float = (44.0 + 46.0 * random) * (1.0 - exp(-behind / 90.0))
			size *= 0.55 + 0.75 * exp(-behind / 500.0)
			if is_still:
				size *= 0.6
			var roll: float = 0.0 if is_still else sin(_time * 7.0 + random * 40.0) * 9.0
			var y: float = terrain.height_at(x) - size * (0.55 if layer else 0.95) + roll
			draw_circle(Vector2(x, y), size, SNOW if layer else SHADE, true, -1.0, false)
			x += PUFF_STEP
	if is_still:
		return
	for i: int in 14:
		var age: float = fposmod(_time * 1.7 + i / 14.0, 1.0)
		var random: float = fposmod(sin(i * 91.17) * 43758.5453, 1.0)
		var place := Vector2(front - 60.0 + age * 130.0 * random, 0.0)
		place.y = terrain.height_at(place.x) - 20.0 - sin(age * PI) * (60.0 + 90.0 * random)
		draw_circle(place, 4.0 + 6.0 * random, Color(SNOW, 1.0 - age), true, -1.0, false)
