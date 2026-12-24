class_name HotAir
extends Area2D
## Hot air over a lake of lava. It carries part of the weight of anything in it,
## so jumps go farther and leave time for flips. The origin is at the near rim.

const BIKE_LAYER: int = 2
const HEIGHT: float = 1500.0
const STREAKS: int = 16
const RISE_TIME: float = 1.5
const COLOR := Color("f3e3cf")

var width: float = 900.0
## Upward acceleration in px/s². Gravity is 1100.
var lift: float = 600.0

var _time: float = 0.0


func _ready() -> void:
	collision_layer = 0
	collision_mask = BIKE_LAYER
	gravity_space_override = Area2D.SPACE_OVERRIDE_COMBINE
	gravity_direction = Vector2.UP
	gravity = lift
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, HEIGHT)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(width * 0.5, 300.0 - HEIGHT * 0.5)
	add_child(collision)


func _process(delta: float) -> void:
	_time += delta
	queue_redraw()


func _draw() -> void:
	for i: int in STREAKS:
		var random: float = fposmod(sin(i * 91.17) * 43758.5453, 1.0)
		var age: float = fposmod(_time / RISE_TIME + random, 1.0)
		var x: float = width * (i + 0.5) / STREAKS
		var y: float = 240.0 - age * 760.0
		var line: PackedVector2Array = []
		for k: int in 7:
			line.append(Vector2(x + sin(k * 0.9 + _time * 4.0 + i) * 7.0, y - k * 15.0))
		draw_polyline(line, Color(COLOR, 0.65 * sin(age * PI)), 4.5, true)
	# Arrows show the direction even where the streaks are faint.
	for i: int in ceili(width / 320.0):
		var tip := Vector2((i + 0.5) * width / ceili(width / 320.0),
				-150.0 - 26.0 * fposmod(_time * 1.4, 1.0))
		draw_polyline([tip + Vector2(-20, 18), tip, tip + Vector2(20, 18)],
				Color(COLOR, 0.9), 7.0, true)
