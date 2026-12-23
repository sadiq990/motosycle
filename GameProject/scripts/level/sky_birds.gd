class_name SkyBirds
extends RefCounted
## Flocks that cross the sky behind the ridges. They depend only on the time
## and the camera, so they cost nothing to keep and never repeat visibly.

## One row per flock: birds, height as a share of the screen, wing length in
## pixels, speed in pixels per second, and how much the camera moves it.
const FLOCKS: Array[Dictionary] = [
	{"count": 9, "height": 0.2, "span": 7.0, "speed": 16.0, "scroll": 0.03},
	{"count": 5, "height": 0.33, "span": 11.0, "speed": -27.0, "scroll": 0.06},
	{"count": 3, "height": 0.1, "span": 15.0, "speed": 40.0, "scroll": 0.09},
]
## Room beside the screen for a whole flock to leave before it comes back.
const MARGIN: float = 420.0


static func draw(canvas: CanvasItem, area: Vector2, focus: Vector2, time: float,
		color: Color) -> void:
	for i: int in FLOCKS.size():
		var flock: Dictionary = FLOCKS[i]
		var span: float = flock["span"]
		var direction: float = signf(flock["speed"])
		var width: float = area.x + MARGIN * 2.0
		var x: float = fposmod(width * (0.3 + [0.0, 0.5, 0.22][i]) + time * flock["speed"]
				- focus.x * flock["scroll"], width) - MARGIN
		var y: float = area.y * flock["height"] - focus.y * flock["scroll"] * 0.4
		for bird: int in flock["count"]:
			# A loose V: birds fall back in turn on either side of the leader.
			var row: float = ceilf(bird * 0.5)
			var side: float = 1.0 if bird % 2 == 0 else -1.0
			var place := Vector2(-direction * row * span * 2.3,
					side * row * span * 1.15 + sin(time * 0.7 + bird * 1.9) * span * 0.5)
			BirdFigure.draw_flying(canvas, Vector2(x, y) + place, span,
					_wing(time, bird + i * 11), direction, color)


## A few beats, then a glide with the wings held slightly up.
static func _wing(time: float, bird: int) -> float:
	var phase: float = time + bird * 0.83
	var effort: float = smoothstep(-0.3, 0.3, sin(phase * 0.9))
	return lerpf(0.3, sin(phase * 9.0), effort)
