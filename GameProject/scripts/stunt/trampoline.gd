class_name Trampoline
extends Node2D
## A stretched bed that throws the bike up. In a row, each one throws the bike to
## the next, so the rider can care about flips and about landing on the wheels.
## The origin is on the ground, in the middle.

const SOUND: AudioStream = preload("res://assets/audio/bounce.wav")
const WIDTH: float = 210.0
const GRAVITY: float = 1100.0
## Seconds before it can throw the bike again.
const REST: float = 0.4
## Air drag shortens a flight by about this much.
const DRIFT: float = 50.0
const SWING_TIME: float = 0.7
const INK := Color("14232a")
const PALE := Color("f0e9db")
const BED := Color("2f6f7a")

## Upward speed in px/s.
var strength: float = 850.0
## Distance to the next one, or zero to keep the speed of the bike.
var reach: float = 0.0

var _since: float = INF
var _sound := AudioStreamPlayer.new()
var _on_screen := VisibleOnScreenNotifier2D.new()


func _ready() -> void:
	_sound.stream = SOUND
	_sound.bus = &"Effects"
	add_child(_sound)
	_on_screen.rect = Rect2(-WIDTH, -120.0, WIDTH * 2.0, 160.0)
	add_child(_on_screen)


## Call it on every physics tick of a ride. It waits for a wheel on the ground, so
## a bounce ends one jump and starts the next.
func advance(bike: Motorcycle, delta: float) -> void:
	_since += delta
	if _since < REST or bike.is_crashed:
		return
	for wheel: BikeWheel in [bike.rear_wheel, bike.front_wheel]:
		if wheel.is_grounded and absf(wheel.global_position.x - position.x) < WIDTH * 0.5:
			_throw(bike)
			return


func reset() -> void:
	_since = INF


func _throw(bike: Motorcycle) -> void:
	_since = 0.0
	_sound.pitch_scale = clampf(remap(strength, 800.0, 1200.0, 1.0, 1.35), 0.8, 1.5)
	_sound.play()
	var along: float = 0.0
	if reach > 0.0:
		var flight: float = 2.0 * strength / GRAVITY
		along = (position.x + reach + DRIFT - bike.chassis.global_position.x) / flight
	bike.bounce.call_deferred(strength, along)


func _process(_delta: float) -> void:
	if _on_screen.is_on_screen():
		queue_redraw()


func _draw() -> void:
	var half: float = WIDTH * 0.5
	# The bed swings up and down for a moment after a throw.
	var swing: float = 0.0
	if _since < SWING_TIME:
		swing = cos(_since * 26.0) * 16.0 * (1.0 - _since / SWING_TIME)
	for side: float in [-1.0, 1.0]:
		draw_line(Vector2(side * half, 6), Vector2(side * (half + 12.0), -20), INK, 9.0, true)
		draw_circle(Vector2(side * (half + 12.0), -20), 7.0, INK, true, -1.0, true)
	var top: PackedVector2Array = []
	for i: int in 13:
		var share: float = i / 12.0
		top.append(Vector2(lerpf(-half - 10.0, half + 10.0, share), -16.0 - sin(share * PI) * (swing - 8.0)))
	draw_polyline(top, INK, 13.0, true)
	draw_polyline(top, BED, 7.0, true)
	# Arrows show what it does before it is reached.
	for i: int in 2:
		var y: float = -52.0 - i * 24.0
		draw_polyline([Vector2(-20, y + 13.0), Vector2(0, y), Vector2(20, y + 13.0)], INK, 11.0, true)
		draw_polyline([Vector2(-20, y + 13.0), Vector2(0, y), Vector2(20, y + 13.0)], PALE, 5.0, true)
