class_name LavaBomb
extends Node2D
## A glowing rock that falls on a marked place when the bike comes near. It always
## takes the same time, so the rider can speed up or hold back. The origin is where
## it lands.

const SOUND: AudioStream = preload("res://assets/audio/eruption.wav")
const FALL_TIME: float = 1.5
const FROM := Vector2(420, -1350)
const RADIUS: float = 30.0
## Added to the radius for the body of the bike and for each wheel.
const BODY: float = 22.0
const WHEEL: float = 18.0
const BURST_TIME: float = 0.8
const LAVA := Color("c8492a")
const GLOW := Color("f6a54a")
const STONE := Color("3b2425")
const DUST := Color("6d6464")

## The rock lets go when the bike is this far away.
var lead: float = 700.0

## Seconds since the fall began, or less than zero before it.
var _time: float = -1.0
var _shown: float = 0.0
var _sound := AudioStreamPlayer.new()


func _ready() -> void:
	_sound.stream = SOUND
	_sound.bus = &"Effects"
	_sound.pitch_scale = 1.35
	_sound.volume_db = -5.0
	add_child(_sound)


## Call it on every physics tick of a ride.
func advance(bike: Motorcycle, delta: float) -> void:
	if _time < 0.0:
		var x: float = bike.chassis.global_position.x
		if x < position.x - lead or x > position.x:
			return
		_time = 0.0
	var before: float = _time
	_time += delta
	if before < FALL_TIME and _time >= FALL_TIME:
		_sound.play()
	if _time < FALL_TIME and not bike.is_crashed and _hits(bike):
		bike.crash(&"rock")


func reset() -> void:
	_time = -1.0


func _hits(bike: Motorcycle) -> bool:
	var rock: Vector2 = position + _place()
	return (rock.distance_to(bike.chassis.global_position) < RADIUS + BODY
			or rock.distance_to(bike.rear_wheel.global_position) < RADIUS + WHEEL
			or rock.distance_to(bike.front_wheel.global_position) < RADIUS + WHEEL)


func _place() -> Vector2:
	return FROM * (1.0 - clampf(_time / FALL_TIME, 0.0, 1.0))


func _process(delta: float) -> void:
	_shown += delta
	queue_redraw()


func _draw() -> void:
	# The mark is there from the start, so the danger is seen before it falls.
	var is_falling: bool = _time >= 0.0 and _time < FALL_TIME
	var pulse: float = 0.5 + 0.5 * sin(_shown * (22.0 if is_falling else 4.0))
	if _time < FALL_TIME:
		for side: float in [-1.0, 1.0]:
			draw_colored_polygon([Vector2(side * 62.0, -30), Vector2(side * 62.0, -2),
					Vector2(side * 36.0, -2)], Color(GLOW, 0.45 + 0.55 * pulse))
		draw_line(Vector2(-60, 0), Vector2(60, 0), Color(LAVA, 0.6 + 0.4 * pulse), 7.0, true)
	if is_falling:
		_draw_rock()
	elif _time >= FALL_TIME and _time < FALL_TIME + BURST_TIME:
		_draw_burst()


func _draw_rock() -> void:
	var rock: Vector2 = _place()
	var back: Vector2 = FROM.normalized()
	for i: int in 7:
		draw_circle(rock + back * (22.0 + i * 24.0), RADIUS * (0.85 - i * 0.1),
				Color(GLOW if i < 3 else DUST, 0.5 - i * 0.06), true, -1.0, true)
	draw_circle(rock, RADIUS, LAVA, true, -1.0, true)
	draw_circle(rock + back * -4.0, RADIUS * 0.72, STONE, true, -1.0, true)
	draw_arc(rock, RADIUS - 2.0, 0.0, TAU, 28, GLOW, 3.0, true)


func _draw_burst() -> void:
	var age: float = (_time - FALL_TIME) / BURST_TIME
	for i: int in 12:
		var random: float = fposmod(sin(i * 37.7) * 24634.6345, 1.0)
		var way: Vector2 = Vector2.from_angle(-PI * (0.08 + 0.84 * i / 11.0))
		var place: Vector2 = way * (60.0 + 190.0 * random) * age + Vector2.DOWN * 120.0 * age * age
		draw_circle(place, 4.0 + random * 6.0, Color(GLOW if i % 2 else DUST, 1.0 - age),
				true, -1.0, true)
