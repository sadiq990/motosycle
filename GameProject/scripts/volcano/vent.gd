class_name Vent
extends Node2D
## A crack in the ground that erupts under the bike and throws it up. The speed
## it adds is always the same, so the jump can be learned. The origin is on the
## ground, in the middle.

const SOUND: AudioStream = preload("res://assets/audio/eruption.wav")
const BIKE_LAYER: int = 2
const WIDTH: float = 90.0
## Seconds before it can throw the bike again.
const REST: float = 1.0
const BURST_TIME: float = 1.1
const GRAVITY: float = 1100.0
const BOMBS: int = 14
const DARK := Color("14232a")
const LAVA := Color("c8492a")
const GLOW := Color("f6a54a")
const SMOKE := Color("6d6464")

## Upward speed in px/s.
var strength: float = 800.0

var _time: float = 0.0
## Seconds since the last eruption.
var _since: float = INF
var _sound := AudioStreamPlayer.new()


func _ready() -> void:
	var touch := Area2D.new()
	touch.collision_layer = 0
	touch.collision_mask = BIKE_LAYER
	var shape := RectangleShape2D.new()
	shape.size = Vector2(WIDTH * 0.5, 30.0)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(0, -15)
	touch.add_child(collision)
	touch.body_entered.connect(_on_body_entered)
	add_child(touch)
	_sound.stream = SOUND
	_sound.bus = &"Effects"
	add_child(_sound)


func _physics_process(delta: float) -> void:
	_time += delta
	_since += delta


func _process(_delta: float) -> void:
	queue_redraw()


func _on_body_entered(body: Node2D) -> void:
	var bike := body.get_parent() as Motorcycle
	if bike == null or bike.is_crashed or _since < REST:
		return
	_since = 0.0
	_sound.play()
	bike.throw_up.call_deferred(strength)


func _draw() -> void:
	# Smoke rises all the time, so a vent is seen before it is reached.
	for i: int in 6:
		var age: float = fposmod(_time * 0.55 + i / 6.0, 1.0)
		draw_circle(Vector2(sin(age * 5.0 + i) * 10.0, -12.0 - age * 130.0), 7.0 + age * 17.0,
				Color(SMOKE, 0.34 * (1.0 - age)), true, -1.0, true)
	if _since < BURST_TIME:
		_draw_burst()
	var half: float = WIDTH * 0.5
	for side: float in [-1.0, 1.0]:
		draw_colored_polygon([Vector2(side * (half + 22.0), 3), Vector2(side * half, -9),
				Vector2(side * (half - 14.0), -9), Vector2(side * (half - 26.0), 3)], DARK)
	draw_rect(Rect2(-half + 20.0, -3.0, WIDTH - 40.0, 8.0), LAVA)
	draw_rect(Rect2(-half + 26.0, -3.0, WIDTH - 52.0, 3.0), GLOW)


func _draw_burst() -> void:
	var fade: float = 1.0 - _since / BURST_TIME
	var height: float = 260.0 * minf(_since * 9.0, 1.0) * fade
	draw_colored_polygon([Vector2(-20, 0), Vector2(-9, -height), Vector2(9, -height),
			Vector2(20, 0)], Color(LAVA, 0.9 * fade))
	draw_colored_polygon([Vector2(-9, 0), Vector2(-3, -height * 0.8), Vector2(3, -height * 0.8),
			Vector2(9, 0)], Color(GLOW, fade))
	for i: int in BOMBS:
		var random: float = fposmod(sin(i * 91.17) * 43758.5453, 1.0)
		var speed := Vector2((random - 0.5) * 460.0, -strength * (0.45 + 0.4 * fposmod(random * 7.0, 1.0)))
		var place: Vector2 = speed * _since + Vector2.DOWN * 0.5 * GRAVITY * _since * _since
		if place.y < 4.0:
			draw_circle(place, 3.0 + random * 4.0, Color(GLOW if i % 3 == 0 else LAVA, fade),
					true, -1.0, true)
