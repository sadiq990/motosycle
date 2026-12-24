class_name DailyCourse
extends RefCounted
## Lays out the Last Light track for one day. The date is the only input, so
## everyone who rides on that day meets the same track.
##
## The track is a chain of short pieces. Each piece has its own proven shape and
## starts and ends on level ground, so any order of pieces can be ridden.
## tests/check_daily.gd rides many days to confirm it.

const ID: StringName = &"last_light"
const LENGTH: float = 100000.0
const ROCK: SurfaceType = preload("res://resources/surfaces/rock.tres")
const GRAVEL: SurfaceType = preload("res://resources/surfaces/gravel.tres")
const ICE: SurfaceType = preload("res://resources/surfaces/ice.tres")
const WATER: SurfaceType = preload("res://resources/surfaces/water.tres")
## Pieces between two gates.
const PIECES_PER_GATE: int = 2
## A mega ramp comes after every third gate, starting with the second.
const MEGA_EVERY: int = 3
## The track stays between these heights, so it never leaves the backdrop behind.
const HIGHEST: float = -900.0
const LOWEST: float = 900.0

var _random := RandomNumberGenerator.new()
var _points: PackedVector2Array = [Vector2(-500, 0), Vector2(600, 0)]
var _corners: PackedInt32Array = []
var _zones: Array[SurfaceZone] = []
var _gates: PackedFloat32Array = []
var _at := Vector2(600, 0)
## 0 at the start of the track, 1 at its end.
var _challenge: float = 0.0


static func build(day: String) -> LevelData:
	return DailyCourse.new()._build(day)


static func today() -> String:
	return Time.get_date_string_from_system()


func _build(day: String) -> LevelData:
	_random.seed = hash("gravity rush " + day)
	_add_zone(-500.0, ROCK)
	var last: int = -1
	while _at.x < LENGTH:
		_challenge = _at.x / LENGTH
		for i: int in PIECES_PER_GATE:
			last = _add_piece(last)
		if _gates.size() % MEGA_EVERY == 1:
			_mega_ramp()
		_line(200.0)
		_gates.append(_at.x)
		_line(200.0)
	var level := LevelData.new()
	level.id = ID
	level.title = "Last Light"
	level.idea = "Ride until dark"
	level.finish_x = _gates[_gates.size() - 1] + 1200.0
	_line(4200.0)
	level.points = _points
	level.corners = _corners
	level.zones = _zones
	# The last gate would only double the finish.
	level.checkpoints = _gates.slice(0, -1)
	return level


## Adds one piece that differs from the last, and returns which.
func _add_piece(last: int) -> int:
	var pieces: Array[Callable] = [_hill, _rollers, _steps_up, _steps_down, _climb, _descent,
			_loose_ground, _twin_peaks, _long_jump]
	if _challenge > 0.04:
		pieces.append(_water_gap)
	if _challenge > 0.12:
		pieces.append(_ice_flat)
	var choice: int = _random.randi_range(0, pieces.size() - 1)
	if choice == last:
		choice = (choice + 1) % pieces.size()
	if _at.y < HIGHEST:
		choice = pieces.find(_descent)
	elif _at.y > LOWEST:
		choice = pieces.find(_climb)
	pieces[choice].call()
	return choice


func _hill() -> void:
	var height: float = _between(60.0, 130.0)
	_line(150.0)
	_line(380.0, -height)
	_line(_between(150.0, 280.0))
	_line(400.0, height)


func _rollers() -> void:
	var width: float = _between(140.0, 170.0)
	_line(200.0)
	for i: int in _random.randi_range(4, 7):
		_line(width, -_between(34.0, 46.0))
		_line(width, _points[_points.size() - 2].y - _at.y)


func _steps_up() -> void:
	_line(200.0)
	for i: int in _random.randi_range(2, 4):
		var rise: float = _between(24.0, 30.0 + 8.0 * _challenge)
		_corner()
		_line(rise, -rise)
		_corner()
		_line(_between(260.0, 330.0))


func _steps_down() -> void:
	_line(220.0)
	for i: int in _random.randi_range(2, 4):
		_corner()
		_line(1.0, _between(40.0, 70.0))
		_corner()
		_line(_between(290.0, 360.0))


func _climb() -> void:
	_line(160.0)
	_line(_between(560.0, 720.0), -_between(220.0, 290.0))
	_line(220.0)


func _descent() -> void:
	_line(160.0)
	_line(_between(560.0, 760.0), _between(220.0, 300.0))
	_line(260.0)


func _loose_ground() -> void:
	var height: float = _between(50.0, 100.0)
	_add_zone(_at.x, GRAVEL)
	_line(260.0)
	_line(420.0, -height)
	_line(200.0)
	_line(420.0, height)
	_line(160.0)
	_add_zone(_at.x, ROCK)


func _ice_flat() -> void:
	_line(180.0)
	_add_zone(_at.x, ICE)
	_line(_between(260.0, 420.0))
	_add_zone(_at.x, ROCK)
	_line(260.0)


func _twin_peaks() -> void:
	_line(260.0)
	for i: int in 2:
		_line(170.0, -_between(66.0, 88.0))
		_corner()
		_line(170.0, _points[_points.size() - 2].y - _at.y)
	_line(160.0)


## A crest with a long fall behind it: the place for a flip.
func _long_jump() -> void:
	_line(420.0)
	_line(320.0, -_between(110.0, 145.0))
	_corner()
	_line(440.0, _between(320.0, 360.0))
	_line(240.0, 36.0)
	_line(260.0)


## A run down, a tall ramp, and a long fall beside a slope: room for two or more
## flips. The slope is as steep as the fall, so late landings stay soft.
func _mega_ramp() -> void:
	_line(200.0)
	_line(520.0, 270.0)
	_line(120.0)
	_line(420.0, -_between(200.0, 230.0))
	_corner()
	# The deeper the drop, the longer the fall.
	_line(260.0, _between(190.0, 260.0 + 260.0 * _challenge))
	_line(620.0, 640.0)
	_line(420.0, 250.0)
	_line(500.0, 70.0)
	_line(200.0)


func _water_gap() -> void:
	var rise: float = _between(76.0, 86.0)
	_line(480.0)
	_line(320.0, -rise)
	_corner()
	_line(1.0, 250.0)
	_corner()
	_add_zone(_at.x, WATER)
	_line(_between(190.0, 230.0 + 80.0 * _challenge))
	_corner()
	_add_zone(_at.x, ROCK)
	_line(1.0, -(250.0 - 34.0))
	_corner()
	_line(260.0)
	_line(380.0, rise - 34.0)
	_line(120.0)


## Moves on by this much. Positive `down` goes downhill.
func _line(along: float, down: float = 0.0) -> void:
	_at += Vector2(along, down)
	_points.append(_at)


## Keeps the point just added sharp.
func _corner() -> void:
	_corners.append(_points.size() - 1)


func _add_zone(x: float, surface: SurfaceType) -> void:
	var zone := SurfaceZone.new()
	zone.start_x = x
	zone.surface = surface
	_zones.append(zone)


func _between(low: float, high: float) -> float:
	return _random.randf_range(low, high)
