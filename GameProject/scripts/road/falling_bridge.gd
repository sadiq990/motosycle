class_name FallingBridge
extends Node2D
## A plank bridge that gives way behind the rider. Planks drop one after another
## from the near end, so only the speed of the crossing decides. The origin is at
## the near end of the deck, level with the ground.

const PLANK: float = 50.0
const THICKNESS: float = 14.0
## Head start in seconds between the first touch and the first plank to fall.
const HEAD_START: float = 0.35
const RATTLE_TIME: float = 0.18
const FALL: float = 1500.0
const GONE: float = 2.0
const SOUND: AudioStream = preload("res://assets/audio/plank.wav")
const BIKE_LAYER: int = 2
const DARK := Color("14232a")
const PALE := Color("8fa3a6")

var length: float = 800.0
## How fast the falling end follows the rider, in px/s.
var pace: float = 450.0
var friction: float = 1.2

var _planks: Array[CollisionShape2D] = []
## Seconds since the first touch, or less than zero before it.
var _time: float = -1.0
var _sound := AudioStreamPlayer.new()


func _ready() -> void:
	var deck := StaticBody2D.new()
	deck.collision_layer = 1
	deck.collision_mask = 0
	deck.physics_material_override = PhysicsMaterial.new()
	deck.physics_material_override.friction = friction
	add_child(deck)
	var touch := Area2D.new()
	touch.collision_layer = 0
	touch.collision_mask = BIKE_LAYER
	touch.body_entered.connect(func(_body: Node2D) -> void: _start())
	add_child(touch)
	_sound.stream = SOUND
	_sound.bus = &"Effects"
	_sound.max_polyphony = 3
	add_child(_sound)
	var count: int = ceili(length / PLANK)
	for i: int in count:
		_planks.append(_add_box(deck, Vector2((i + 0.5) * PLANK, THICKNESS * 0.5),
				Vector2(PLANK, THICKNESS)))
	_add_box(touch, Vector2(length * 0.5, -10.0), Vector2(length - 60.0, 30.0))


func _physics_process(delta: float) -> void:
	if _time < 0.0:
		return
	_time += delta
	for i: int in _planks.size():
		if not _planks[i].disabled and _fallen(i) > 0.0:
			_planks[i].disabled = true
			# Every second one is enough to hear the bridge coming closer.
			if i % 2 == 0:
				_sound.pitch_scale = 0.9 + 0.07 * (i % 5)
				_sound.play()


func _process(_delta: float) -> void:
	if _time >= 0.0:
		queue_redraw()


## Puts the planks back for the next attempt.
func reset() -> void:
	_time = -1.0
	for plank: CollisionShape2D in _planks:
		plank.set_deferred(&"disabled", false)
	queue_redraw()


func _start() -> void:
	if _time < 0.0:
		_time = 0.0


## Seconds since this plank let go. Negative while it still holds.
func _fallen(index: int) -> float:
	return _time - HEAD_START - index * PLANK / pace


func _add_box(parent: CollisionObject2D, place: Vector2, size: Vector2) -> CollisionShape2D:
	var shape := RectangleShape2D.new()
	shape.size = size
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = place
	parent.add_child(collision)
	return collision


func _draw() -> void:
	for end: float in [0.0, _planks.size() * PLANK]:
		draw_line(Vector2(end, 24), Vector2(end, -46), DARK, 8.0, true)
	for i: int in _planks.size():
		var fallen: float = _fallen(i) if _time >= 0.0 else -1.0
		if fallen > GONE:
			continue
		var place := Vector2((i + 0.5) * PLANK, THICKNESS * 0.5)
		var turn: float = 0.0
		if fallen > 0.0:
			place.y += 0.5 * FALL * fallen * fallen
			turn = fallen * (2.2 if i % 2 else -1.7)
		elif fallen > -RATTLE_TIME:
			turn = 0.06 * sin(_time * 90.0 + i)
		draw_set_transform(place, turn)
		draw_rect(Rect2(-PLANK * 0.5 + 2.0, -THICKNESS * 0.5, PLANK - 4.0, THICKNESS), DARK)
		draw_rect(Rect2(-PLANK * 0.5 + 2.0, -THICKNESS * 0.5, PLANK - 4.0, 4.0), PALE)
	draw_set_transform(Vector2.ZERO)
