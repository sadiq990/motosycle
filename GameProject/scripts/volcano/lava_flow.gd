class_name LavaFlow
extends Node2D
## Lava that chases the rider along one stretch of the track. It always starts the
## same distance behind and never changes its pace, so a chase can be learned.
## It cools at the end of its stretch.

const SOUND: AudioStream = preload("res://assets/audio/rumble_loop.wav")
## The bike has to move before the chase begins.
const WAKE_SPEED: float = 80.0
## How deep a wheel may sink into the front before the ride ends.
const REACH: float = 24.0
const THICKNESS: float = 84.0
const SHOWN: float = 1900.0
const STEP: float = 34.0
## Distance at which the rumble is just audible.
const EARSHOT: float = 900.0
const LAVA := Color("c8492a")
const DEEP := Color("8c3323")
const CRUST := Color("4a2622")
const GLOW := Color("f6a54a")

var start_x: float = 0.0
var end_x: float = 0.0
## In px/s.
var pace: float = 450.0
## How far behind the bike it breaks out.
var head_start: float = 640.0
var terrain: Terrain

## Where the lava has got to, or not a number before the chase.
var front: float = NAN
var _time: float = 0.0
var _sound := AudioStreamPlayer.new()


func _ready() -> void:
	_sound.stream = SOUND
	_sound.bus = &"Effects"
	add_child(_sound)


## Call it on every physics tick of a ride.
func advance(bike: Motorcycle, delta: float) -> void:
	var rear: float = minf(bike.rear_wheel.global_position.x, bike.front_wheel.global_position.x)
	if is_nan(front):
		if rear < start_x or rear > end_x or bike.chassis.linear_velocity.x < WAKE_SPEED:
			return
		front = rear - head_start
		_sound.play()
	_time += delta
	front = minf(front + _pace_now() * delta, end_x)
	if front >= end_x:
		_sound.stop()
	else:
		_sound.volume_linear = clampf(1.0 - (rear - front) / EARSHOT, 0.05, 1.0)
		if rear < front - REACH and not bike.is_crashed:
			bike.crash(&"chase")


## In px/s, where the front is now.
func _pace_now() -> float:
	return pace


func reset() -> void:
	front = NAN
	_sound.stop()
	queue_redraw()


func _process(_delta: float) -> void:
	if not is_nan(front):
		queue_redraw()


func _draw() -> void:
	if is_nan(front):
		return
	var is_cold: bool = front >= end_x
	var top: PackedVector2Array = []
	var ground: PackedVector2Array = []
	var x: float = front - SHOWN
	while x <= front:
		var depth: float = THICKNESS * (1.0 - exp((x - front) / 130.0))
		depth += sin(x * 0.021 + _time * 3.0) * 5.0 * minf((front - x) / 100.0, 1.0)
		var height: float = terrain.height_at(x)
		ground.append(Vector2(x, height + 8.0))
		top.append(Vector2(x, height - depth))
		x += STEP
	ground.append(Vector2(front, terrain.height_at(front) + 8.0))
	top.append(Vector2(front, terrain.height_at(front)))
	var hot: Color = CRUST if is_cold else LAVA
	var low: Color = CRUST if is_cold else DEEP
	for i: int in top.size() - 1:
		# One strip at a time, so no outline has to be split into triangles.
		draw_primitive([top[i], top[i + 1], ground[i + 1], ground[i]], [hot, hot, low, low], [])
	if not is_cold:
		draw_polyline(top, GLOW, 6.0, true)
	for i: int in range(2, top.size() - 3, 3):
		# Fixed to the ground, so the crust seems to be carried under the front.
		var random: float = fposmod(sin(i * 91.17) * 43758.5453, 1.0)
		var place: Vector2 = top[i].lerp(ground[i], 0.3 + 0.4 * random)
		draw_colored_polygon([place + Vector2(-15, 0), place + Vector2(-5, -6),
				place + Vector2(12, -4), place + Vector2(17, 3), place + Vector2(0, 7)], CRUST)
