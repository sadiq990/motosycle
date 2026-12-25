class_name IceSheet
extends FallingBridge
## Thin ice on a lake. It breaks behind the rider like a bridge, but it is slick:
## neither gas nor brake does much, so the speed at the edge decides.

const GRIP: float = 0.2
const DEPTH: float = 26.0
## The lake reaches up to the ice, but the bed that ends the ride lies lower, so
## a wheel on the ice never touches it.
const WATER_TOP: float = 18.0
const BED: float = 74.0
const WATER := Color("3d6470")
const ICE := Color("dff1f2")
const ICE_LOW := Color("a9cfd6")
const CRACK := Color("5d8f9b")
const SINK_TIME: float = 1.1


func _init() -> void:
	friction = GRIP


func _draw() -> void:
	draw_rect(Rect2(9, WATER_TOP, length - 18.0, BED - WATER_TOP), WATER)
	for i: int in _planks.size():
		var fallen: float = _fallen(i) if _time >= 0.0 else -1.0
		if fallen > SINK_TIME:
			continue
		var place := Vector2((i + 0.5) * PLANK, 0.0)
		var turn: float = 0.0
		if fallen > 0.0:
			# A floe tips over and goes under instead of dropping.
			place.y += 95.0 * fallen * fallen
			turn = fallen * (0.9 if i % 2 else -0.8)
		draw_set_transform(place, turn)
		var half: float = PLANK * 0.5 - (1.5 if fallen > 0.0 else -0.5)
		draw_primitive([Vector2(-half, 0), Vector2(half, 0), Vector2(half, DEPTH * 0.7),
				Vector2(-half, DEPTH)], [ICE, ICE, ICE_LOW, ICE_LOW], [])
		# Cracks run ahead of the break. A few are there from the start.
		var warned: bool = _time >= 0.0 and fallen > -0.7
		if warned or i % 4 == 1:
			var bend: float = 9.0 if i % 2 else -7.0
			draw_polyline([Vector2(-8, 0), Vector2(bend, 8), Vector2(2, 15), Vector2(bend * 1.4, 22)],
					CRACK, 3.0 if warned else 2.0, true)
	draw_set_transform(Vector2.ZERO)
