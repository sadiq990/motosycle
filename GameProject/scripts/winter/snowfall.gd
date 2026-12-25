class_name Snowfall
## Falling snow and northern lights for the backdrop, drawn onto its canvas.

const FLAKES: int = 90
const PALE := Color("fbfdfd")
const GREEN := Color("7fd0b4")
const BLUE := Color("7ea6cf")


static func draw(canvas: CanvasItem, area: Vector2, focus: Vector2, time: float,
		strength: float) -> void:
	for i: int in roundi(FLAKES * strength):
		var random: float = fposmod(sin(i * 91.17) * 43758.5453, 1.0)
		# Near flakes are larger, fall faster, and move more with the view.
		var near: float = 0.35 + 0.65 * fposmod(i * 0.61803, 1.0)
		var place := Vector2(
				fposmod(random * 3000.0 - focus.x * 0.35 * near - time * 70.0 * near
						+ sin(time * 1.3 + i) * 14.0, area.x + 20.0) - 10.0,
				fposmod(random * 7919.0 - focus.y * 0.3 * near + time * 110.0 * near, area.y + 20.0) - 10.0)
		var size: float = 1.5 + 3.5 * near
		canvas.draw_rect(Rect2(place, Vector2(size, size)), Color(PALE, 0.35 + 0.55 * near))


## Curtains of light that wave slowly above the ridges.
static func draw_aurora(canvas: CanvasItem, area: Vector2, focus: Vector2, time: float,
		strength: float) -> void:
	for band: int in 2:
		var color: Color = GREEN if band == 0 else BLUE
		var before := Vector2.ZERO
		var tall_before: float = 0.0
		var glow_before: float = 0.0
		var step: float = area.x / 40.0
		for i: int in 42:
			var x: float = i * step
			var at: float = x * 0.0042 + focus.x * 0.00004 + band * 2.4
			var foot := Vector2(x, area.y * (0.34 + band * 0.07)
					+ sin(at * 1.7 + time * 0.16) * 46.0 + sin(at * 4.1 - time * 0.23) * 15.0)
			var tall: float = area.y * (0.2 + 0.07 * sin(at * 3.3 + time * 0.31))
			var glow: float = strength * (0.3 + 0.2 * sin(at * 6.7 + time * 0.5))
			if i > 0:
				canvas.draw_primitive([before, foot, foot - Vector2(0, tall),
						before - Vector2(0, tall_before)], [Color(color, glow_before),
						Color(color, glow), Color(color, 0.0), Color(color, 0.0)], [])
			before = foot
			tall_before = tall
			glow_before = glow
