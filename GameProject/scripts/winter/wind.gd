class_name Wind
extends Area2D
## Steady wind along the track. It pushes the bike forward or back, most of all
## in the air, where nothing holds against it. It never changes, so each jump can
## be learned. The origin is at the near end.

const BIKE_LAYER: int = 2
const HEIGHT: float = 1500.0
const STREAKS: int = 22
const PALE := Color("f7fbfb")

var width: float = 900.0
## Push in px/s². Negative blows against the rider.
var push: float = 300.0

var _time: float = 0.0
var _on_screen := VisibleOnScreenNotifier2D.new()


func _ready() -> void:
	collision_layer = 0
	collision_mask = BIKE_LAYER
	gravity_space_override = Area2D.SPACE_OVERRIDE_COMBINE
	gravity_direction = Vector2.RIGHT
	gravity = push
	var shape := RectangleShape2D.new()
	shape.size = Vector2(width, HEIGHT)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(width * 0.5, 300.0 - HEIGHT * 0.5)
	add_child(collision)
	_on_screen.rect = Rect2(0, -600.0, width, 900.0)
	add_child(_on_screen)


func _process(delta: float) -> void:
	_time += delta
	if _on_screen.is_on_screen():
		queue_redraw()


func _draw() -> void:
	var way: float = signf(push)
	var speed: float = way * (260.0 + absf(push) * 1.6)
	for i: int in STREAKS:
		var random: float = fposmod(sin(i * 91.17) * 43758.5453, 1.0)
		var x: float = fposmod(random * width * 7.0 + _time * speed * (0.8 + 0.4 * random), width)
		var y: float = 60.0 - 520.0 * fposmod(i * 0.61803, 1.0)
		# Streaks fade at both ends of the windy stretch.
		var fade: float = clampf(minf(x, width - x) / 120.0, 0.0, 1.0)
		var line: PackedVector2Array = []
		for k: int in 6:
			line.append(Vector2(x - way * k * 22.0, y + sin(k * 0.8 + _time * 5.0 + i) * 4.0))
		draw_polyline(line, Color(PALE, 0.7 * fade), 4.0, true)
	# Arrows show the direction in a still picture too.
	var count: int = ceili(width / 380.0)
	for i: int in count:
		var tip := Vector2((i + 0.5) * width / count + way * 26.0 * fposmod(_time * 1.4, 1.0), -190.0)
		draw_polyline([tip + Vector2(-18.0 * way, -20), tip, tip + Vector2(-18.0 * way, 20)],
				Color(PALE, 0.95), 7.0, true)
