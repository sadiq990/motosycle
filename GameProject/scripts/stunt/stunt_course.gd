class_name StuntCourse
extends DailyCourse
## Lays out a stunt park from the names of its pieces. Like the pieces of the long
## roads, each one starts and ends on level ground.

const GATE: String = "|"
const GRAVITY: float = 1100.0
## Height of the centre of a rolling bike above the ground.
const RIDE_HEIGHT: float = 82.0
const PIT: float = 520.0

var _trampolines: PackedVector3Array = []
var _boosts: PackedVector2Array = []
var _rings: PackedVector2Array = []


static func build_park(park: StuntPark) -> LevelData:
	return StuntCourse.new()._build_park(park)


func _build_park(park: StuntPark) -> LevelData:
	_random.seed = hash("stunt " + park.id)
	_has_volcano = false
	_add_zone(-500.0, ROCK)
	for piece: String in park.pieces:
		_add_named(piece)
	_line(300.0)
	var level := LevelData.new()
	level.id = park.id
	level.title = park.title
	level.idea = park.idea
	level.sky = park.sky
	level.finish_x = _at.x
	_line(3000.0)
	level.points = _points
	level.corners = _corners
	level.zones = _zones
	level.checkpoints = _gates
	level.trampolines = _trampolines
	level.boosts = _boosts
	level.rings = _rings
	return level


func _add_named(piece: String) -> void:
	match piece:
		GATE:
			_line(220.0)
			_gates.append(_at.x)
			_line(220.0)
		"kicker":
			_kicker()
		"mega":
			_boost(420.0)
			_big_ramp(230.0, 420.0)
		"giga":
			_boost(520.0)
			_big_ramp(270.0, 900.0)
		"row2":
			_row([850.0, 1000.0])
		"row3":
			_row([850.0, 950.0, 1100.0])
		"row4":
			_row([850.0, 950.0, 1050.0, 1200.0])
		"canyon3":
			_canyon([900.0, 950.0, 1100.0])
		"canyon4":
			_canyon([900.0, 1000.0, 1050.0, 1200.0])
		"wheelie":
			_wheelie_road()
		"waves":
			_waves()
		"climb":
			_climb()
		_:
			push_error("Unknown stunt piece: %s" % piece)


func _boost(length: float) -> void:
	_line(80.0)
	_boosts.append(Vector2(_at.x, length))
	_line(length + 40.0)


## A ramp with room for one flip.
func _kicker() -> void:
	_line(260.0)
	_line(340.0, -130.0)
	_corner()
	_ring_on_flight(700.0, 0.42, 0.42)
	_line(520.0, 400.0)
	_line(340.0, 110.0)
	_line(260.0)


## A tall ramp, a cliff of this height behind it, and a slope as steep as the fall.
func _big_ramp(rise: float, drop: float) -> void:
	_line(460.0, -rise)
	_corner()
	_ring_on_flight(900.0, 0.5, 0.55)
	_ring_on_flight(900.0, 0.5, 1.1)
	_line(240.0, drop)
	_line(700.0, 760.0)
	_line(520.0, 330.0)
	_line(460.0, 90.0)
	_line(260.0)


## Trampolines on the ground, each stronger than the last. The last one throws the
## bike over a slope.
func _row(strengths: Array[float]) -> void:
	_line(300.0)
	for i: int in strengths.size():
		_trampoline(strengths[i], i + 1 == strengths.size())
	_slope_after_throw(strengths[-1])


## The same on pillars. Between them is only water.
func _canyon(strengths: Array[float]) -> void:
	_line(300.0)
	for i: int in strengths.size():
		var is_last: bool = i + 1 == strengths.size()
		var reach: float = _trampoline(strengths[i], is_last, Trampoline.WIDTH * 0.5 + 60.0)
		if is_last:
			break
		_corner()
		_line(1.0, PIT)
		_corner()
		_add_zone(_at.x, WATER)
		_line(reach - Trampoline.WIDTH - 122.0)
		_corner()
		_add_zone(_at.x, ROCK)
		_line(1.0, -PIT)
		_corner()
	_slope_after_throw(strengths[-1])


## Adds one trampoline with level ground around it, and returns the distance to the
## next. With `edge`, the ground ends that far behind the middle.
func _trampoline(strength: float, is_last: bool, edge: float = 0.0) -> float:
	var flight: float = 2.0 * strength / GRAVITY
	var reach: float = 0.0 if is_last else snappedf(flight * 480.0, 10.0)
	var before: float = edge if edge > 0.0 else 160.0
	_line(before)
	_trampolines.append(Vector3(_at.x, strength, reach))
	if not is_last:
		_rings.append(_at + Vector2(reach * 0.5,
				-strength * strength / (2.0 * GRAVITY) - RIDE_HEIGHT))
		_line(edge if edge > 0.0 else reach - before)
	else:
		_line(200.0)
	return reach


func _slope_after_throw(strength: float) -> void:
	var fall: float = strength * 0.42
	_line(420.0, fall)
	_line(520.0, fall * 0.9)
	_line(420.0, 70.0)
	_line(280.0)


## A long road that rises a little: easy to hold the front wheel up.
func _wheelie_road() -> void:
	_line(300.0)
	_line(1500.0, -170.0)
	_line(300.0)


## Crests that throw a fast bike from one to the next.
func _waves() -> void:
	_line(260.0)
	for i: int in 3:
		_line(300.0, -100.0)
		_corner()
		_line(420.0, 250.0)
		_line(260.0, 20.0)
	_line(200.0)


## A ring where a bike would be this many seconds after leaving the ramp just built.
func _ring_on_flight(speed: float, slope: float, seconds: float) -> void:
	var velocity: Vector2 = Vector2(1.0, -slope).normalized() * speed
	_rings.append(_at + Vector2(0, -RIDE_HEIGHT) + velocity * seconds
			+ Vector2.DOWN * 0.5 * GRAVITY * seconds * seconds)
