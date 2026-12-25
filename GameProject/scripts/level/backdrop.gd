class_name Backdrop
extends CanvasLayer
## Sky, a low sun, flocks of birds, and three ridge layers that scroll at different rates, with
## mist between them and conifers on the nearest.

const SCROLL: Array[float] = [0.04, 0.1, 0.2]
const BASE_HEIGHT: Array[float] = [0.52, 0.64, 0.78]
const AMPLITUDE: Array[float] = [90.0, 75.0, 55.0]
const STEP: float = 24.0
const TREE_SPACING: float = 34.0

## Pixels per second that the view moves by itself when there is no camera.
const DRIFT: float = 60.0
const STARS: int = 110
const VOLCANO_ROCK := Color("3b2e2e")
const MOON := Color("f2efe2")
const MOON_SEA := Color("dcd9cc")

var camera: Camera2D
var palette: SkyPalette = preload("res://resources/skies/day.tres")

## From 0, hidden, to 1.
var volcano: float = 0.0
## Where on the track the volcano is straight ahead.
var volcano_x: float = 0.0

## How much snow falls, from 0 to 1.
var snow: float = 0.0

var _drifted: float = 0.0

@onready var _canvas: Control = $Canvas


func _ready() -> void:
	_canvas.draw.connect(_draw_backdrop)


func _process(delta: float) -> void:
	_drifted += DRIFT * delta
	_canvas.queue_redraw()


func _draw_backdrop() -> void:
	var area: Vector2 = _canvas.size
	_canvas.draw_polygon(
			[Vector2.ZERO, Vector2(area.x, 0), area, Vector2(0, area.y)],
			[palette.top, palette.top, palette.horizon, palette.horizon])
	var focus: Vector2 = camera.global_position if camera else Vector2(_drifted, 0.0)
	var sun: Vector2 = area * palette.sun_place - focus * 0.01
	_draw_stars(area, focus)
	if palette.aurora > 0.0:
		Snowfall.draw_aurora(_canvas, area, focus, _drifted / DRIFT, palette.aurora)
	_draw_moon(area * palette.moon_place - focus * 0.004)
	_canvas.draw_circle(sun, 74.0, Color(palette.sun, 0.35), true, -1.0, true)
	_canvas.draw_circle(sun, 46.0, palette.sun, true, -1.0, true)
	SkyBirds.draw(_canvas, area, focus, _drifted / DRIFT, palette.ridges[1].darkened(0.25))
	for i: int in palette.ridges.size():
		var scroll: float = focus.x * SCROLL[i]
		var base: float = area.y * BASE_HEIGHT[i] - focus.y * SCROLL[i] * 0.4
		# Sample on a world-anchored grid so peaks do not shimmer while scrolling.
		var x: float = -fposmod(scroll, STEP)
		var ridge: PackedVector2Array = [Vector2(x, area.y + 1.0)]
		while x <= area.x + STEP:
			ridge.append(Vector2(x, minf(base - _ridge_height(x + scroll, i), area.y)))
			x += STEP
		ridge.append(Vector2(x - STEP, area.y + 1.0))
		_canvas.draw_colored_polygon(ridge, palette.ridges[i])
		if i == 0 and volcano > 0.0:
			_draw_volcano(area, focus)
		if i == palette.ridges.size() - 1:
			_draw_trees(area, scroll, base, i)
		else:
			_draw_mist(area, base)
	if snow > 0.0:
		Snowfall.draw(_canvas, area, focus, _drifted / DRIFT, snow)


## Stars turn on one after another and stay above the ridges.
func _draw_stars(area: Vector2, focus: Vector2) -> void:
	if palette.stars <= 0.0:
		return
	var time: float = _drifted / DRIFT
	for i: int in STARS:
		var random: float = fposmod(sin(i * 91.17) * 43758.5453, 1.0)
		var place := Vector2(fposmod(i * 0.61803 * area.x - focus.x * 0.004, area.x),
				area.y * 0.6 * fposmod(sin(i * 12.9898) * 24634.6345, 1.0))
		var glow: float = clampf(palette.stars * 2.0 - random, 0.0, 1.0)
		glow *= 0.72 + 0.28 * sin(time * (0.8 + random) + i)
		# Fainter near the bright horizon.
		glow *= 1.0 - place.y / (area.y * 0.75)
		var size: float = 1.4 + random * random * 1.8
		_canvas.draw_rect(Rect2(place, Vector2.ONE * size), Color(MOON, glow))


func _draw_moon(place: Vector2) -> void:
	if palette.moonlight <= 0.0:
		return
	_canvas.draw_circle(place, 96.0, Color(MOON, 0.05 * palette.moonlight), true, -1.0, true)
	_canvas.draw_circle(place, 66.0, Color(MOON, 0.09 * palette.moonlight), true, -1.0, true)
	_canvas.draw_circle(place, 40.0, Color(MOON, palette.moonlight), true, -1.0, true)
	for sea: Vector3 in [Vector3(-13, -9, 10), Vector3(11, 5, 8), Vector3(-6, 15, 6),
			Vector3(14, -15, 5)]:
		_canvas.draw_circle(place + Vector2(sea.x, sea.y), sea.z,
				Color(MOON_SEA, palette.moonlight), true, -1.0, true)


## Far away, so it hardly moves while the player rides past.
func _draw_volcano(area: Vector2, focus: Vector2) -> void:
	var foot := Vector2(area.x * 0.66 - (focus.x - volcano_x) * 0.012, area.y * 0.92)
	VolcanoFigure.draw(_canvas, foot, volcano, _drifted / DRIFT,
			palette.ridges[1].lerp(VOLCANO_ROCK, 0.5), palette.ridges[2])


## Mist settles in the valley in front of a ridge.
func _draw_mist(area: Vector2, base: float) -> void:
	var top: float = minf(base - 20.0, area.y)
	var bottom: float = minf(base + 130.0, area.y)
	var clear := Color(palette.mist, 0.0)
	var dense := Color(palette.mist, 0.5)
	_canvas.draw_polygon([Vector2(0, top), Vector2(area.x, top), Vector2(area.x, bottom),
			Vector2(0, bottom)], [clear, clear, dense, dense])
	if bottom < area.y:
		_canvas.draw_rect(Rect2(0, bottom, area.x, area.y - bottom), dense)


func _draw_trees(area: Vector2, scroll: float, base: float, layer: int) -> void:
	var index: int = floori(scroll / TREE_SPACING) - 1
	while index * TREE_SPACING - scroll < area.x + TREE_SPACING:
		var random: float = fposmod(sin(index * 78.233) * 43758.5453, 1.0)
		# Trees gather in stands, with open ground between them.
		if sin(index * 0.37) + random > 0.5:
			var x: float = index * TREE_SPACING + random * 20.0
			var foot := Vector2(x - scroll, base - _ridge_height(x, layer) + 4.0)
			var height: float = 30.0 + random * 34.0
			for tier: int in 3:
				var width: float = height * (0.2 - tier * 0.045)
				var low: Vector2 = foot + Vector2.UP * height * tier * 0.26
				_canvas.draw_colored_polygon([low + Vector2(-width, 0),
						low + Vector2(0, -height * 0.48), low + Vector2(width, 0)], palette.ridges[layer])
		index += 1


func _ridge_height(x: float, layer: int) -> float:
	var phase: float = layer * 37.0
	var broad: float = 1.0 - absf(sin(x * 0.0031 + phase))
	var detail: float = 1.0 - absf(sin(x * 0.0087 + phase * 1.7))
	return (broad * 0.75 + detail * 0.25) * AMPLITUDE[layer]
