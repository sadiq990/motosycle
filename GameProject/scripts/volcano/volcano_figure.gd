class_name VolcanoFigure
## Draws an erupting volcano behind the ridges.

const LAVA := Color("c8492a")
const GLOW := Color("f6a54a")
const WIDTH: float = 400.0
const HEIGHT: float = 440.0
const CRATER: float = 34.0
## Seconds from one burst to the next.
const PERIOD: float = 3.4
const BOMBS: int = 9


## `foot` is the middle of the base. `shown` goes from 0, sunk behind the ridges,
## to 1.
static func draw(canvas: CanvasItem, foot: Vector2, shown: float, time: float, rock: Color,
		smoke: Color) -> void:
	var top: Vector2 = foot + Vector2.UP * HEIGHT * shown
	var burst: float = fposmod(time, PERIOD)
	for i: int in 9:
		var age: float = fposmod(time * 0.09 + i / 9.0, 1.0)
		canvas.draw_circle(top + Vector2(age * 150.0 + sin(age * 9.0 + i) * 12.0, -age * 210.0),
				16.0 + age * 58.0, Color(smoke, 0.5 * (1.0 - age) * shown), true, -1.0, true)
	var heat: float = 0.55 + 0.45 * exp(-burst * 1.6)
	canvas.draw_circle(top, 62.0, Color(GLOW, 0.2 * heat * shown), true, -1.0, true)
	for i: int in BOMBS:
		var random: float = fposmod(sin(i * 37.7) * 24634.6345, 1.0)
		var speed := Vector2((random - 0.5) * 150.0, -150.0 - 90.0 * fposmod(random * 5.0, 1.0))
		var place: Vector2 = speed * burst + Vector2.DOWN * 75.0 * burst * burst
		if place.y < 20.0:
			canvas.draw_circle(top + place, 2.0 + random * 2.5, Color(GLOW, shown), true, -1.0, true)
	var cone: PackedVector2Array = []
	for side: float in [-1.0, 1.0]:
		for i: int in 9:
			var along: float = i / 8.0 if side < 0.0 else 1.0 - i / 8.0
			# Steeper towards the crater.
			var out: float = lerpf(WIDTH, CRATER, 1.0 - pow(1.0 - along, 1.7))
			cone.append(foot + Vector2(side * out, -HEIGHT * shown * along + 4.0))
	canvas.draw_colored_polygon(cone, rock)
	canvas.draw_line(top + Vector2(-CRATER, 4), top + Vector2(CRATER, 4), Color(GLOW, heat), 5.0, true)
	for stream: Vector3 in [Vector3(-12, -46, 120), Vector3(10, 58, 170), Vector3(2, 6, 80)]:
		var path: PackedVector2Array = [top + Vector2(stream.x, 5),
				top + Vector2(lerpf(stream.x, stream.y, 0.35), stream.z * 0.45 * shown),
				top + Vector2(stream.y, stream.z * shown)]
		canvas.draw_polyline(path, Color(LAVA, 0.9), 6.0, true)
		canvas.draw_polyline(path, Color(GLOW, 0.8 * heat), 2.0, true)
