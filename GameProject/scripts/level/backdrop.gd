class_name Backdrop
extends CanvasLayer
## Sky gradient and three ridge layers that scroll at different rates.

const SKY_TOP := Color("c9d6d3")
const SKY_HORIZON := Color("f0e9db")
const RIDGES: Array[Color] = [Color("a9bdbb"), Color("7a9897"), Color("4c6d70")]
const SCROLL: Array[float] = [0.04, 0.1, 0.2]
const BASE_HEIGHT: Array[float] = [0.52, 0.64, 0.78]
const AMPLITUDE: Array[float] = [90.0, 75.0, 55.0]
const STEP: float = 24.0

var camera: Camera2D

@onready var _canvas: Control = $Canvas


func _ready() -> void:
	_canvas.draw.connect(_draw_backdrop)


func _process(_delta: float) -> void:
	_canvas.queue_redraw()


func _draw_backdrop() -> void:
	var area: Vector2 = _canvas.size
	_canvas.draw_polygon(
			[Vector2.ZERO, Vector2(area.x, 0), area, Vector2(0, area.y)],
			[SKY_TOP, SKY_TOP, SKY_HORIZON, SKY_HORIZON])
	var focus: Vector2 = camera.global_position if camera else Vector2.ZERO
	for i: int in RIDGES.size():
		var scroll: float = focus.x * SCROLL[i]
		var base: float = area.y * BASE_HEIGHT[i] - focus.y * SCROLL[i] * 0.4
		# Sample on a world-anchored grid so peaks do not shimmer while scrolling.
		var x: float = -fposmod(scroll, STEP)
		var ridge: PackedVector2Array = [Vector2(x, area.y + 1.0)]
		while x <= area.x + STEP:
			ridge.append(Vector2(x, minf(base - _ridge_height(x + scroll, i), area.y)))
			x += STEP
		ridge.append(Vector2(x - STEP, area.y + 1.0))
		_canvas.draw_colored_polygon(ridge, RIDGES[i])


func _ridge_height(x: float, layer: int) -> float:
	var phase: float = layer * 37.0
	var broad: float = 1.0 - absf(sin(x * 0.0031 + phase))
	var detail: float = 1.0 - absf(sin(x * 0.0087 + phase * 1.7))
	return (broad * 0.75 + detail * 0.25) * AMPLITUDE[layer]
