class_name DailyCourse
extends RefCounted
## Lays out long tracks: Last Light for one day, and the numbered long roads. The
## date or the number is the only input, so everyone meets the same track.
##
## The track is a chain of short pieces. Each piece has its own proven shape and
## starts and ends on level ground, so any order of pieces can be ridden.
## tests/check_daily.gd rides many days to confirm it.

const ID: StringName = &"last_light"
const LENGTH: float = 100000.0
const FIRST_ROAD: float = 70000.0
const ROAD_GROWTH: float = 10000.0
const LONGEST_ROAD: float = 150000.0
const ROCK: SurfaceType = preload("res://resources/surfaces/rock.tres")
const GRAVEL: SurfaceType = preload("res://resources/surfaces/gravel.tres")
const ICE: SurfaceType = preload("res://resources/surfaces/ice.tres")
const WATER: SurfaceType = preload("res://resources/surfaces/water.tres")
const BASALT: SurfaceType = preload("res://resources/surfaces/basalt.tres")
const LAVA: SurfaceType = preload("res://resources/surfaces/lava.tres")
## Share of the track where the volcano starts and ends.
const VOLCANO_FROM: float = 0.24
const VOLCANO_TO: float = 0.56
## Upward speed of a vent beside safe ground, and of one before a lava lake.
const SMALL_VENT: float = 700.0
const BIG_VENT: float = 900.0
## Pieces between two gates.
const PIECES_PER_GATE: int = 2
## A mega ramp comes after every third gate, starting with the second.
const MEGA_EVERY: int = 3
## Speed pieces come after every second gate, and on later roads after every gate.
const ALWAYS_HARD: int = 4
## Slope of a wall, and the radius of its foot and top.
const WALL_SLOPE: float = 1.6
const WALL_FOOT: float = 280.0
const WALL_TOP: float = 120.0
const WALL_STEPS: int = 5
const RAVINE_DEPTH: float = 420.0
## The slowest speed that clears a wall of this height or a ravine of this width,
## measured with all three bikes, with a small margin.
const WALL_SPEEDS: Array[Vector2] = [Vector2(270, 460), Vector2(320, 570), Vector2(370, 690),
		Vector2(400, 770)]
const RAVINE_SPEEDS: Array[Vector2] = [Vector2(220, 580), Vector2(350, 700), Vector2(420, 800)]
## The track stays between these heights, so it never leaves the backdrop behind.
const HIGHEST: float = -900.0
const LOWEST: float = 900.0

var _random := RandomNumberGenerator.new()
var _points: PackedVector2Array = [Vector2(-500, 0), Vector2(600, 0)]
var _corners: PackedInt32Array = []
var _zones: Array[SurfaceZone] = []
var _gates: PackedFloat32Array = []
var _bridges: PackedVector3Array = []
var _signs: PackedVector2Array = []
var _road: int = 0
var _has_volcano: bool = true
## How hard the speed pieces of a duel become, or -1 outside a duel.
var _top_hardness: float = -1.0
var _vents: PackedVector2Array = []
var _is_volcanic: bool = false
var _volcano := Vector2.ZERO
var _last_test: int = -1
var _length: float = LENGTH
var _at := Vector2(600, 0)
## 0 at the start of the track, 1 at its end.
var _challenge: float = 0.0


static func build(day: String) -> LevelData:
	var level: LevelData = DailyCourse.new()._build(day, LENGTH)
	level.id = ID
	level.title = "Last Light"
	level.idea = "Ride until dark"
	return level


## Road 1, 2, 3, and so on without end, each longer than the last up to a limit.
static func build_road(number: int) -> LevelData:
	var course := DailyCourse.new()
	course._road = number
	var level: LevelData = course._build("road %d" % number,
			minf(FIRST_ROAD + (number - 1) * ROAD_GROWTH, LONGEST_ROAD))
	level.id = road_id(number)
	level.title = "Road %d" % number
	level.idea = "Ride through the night"
	level.tip_places = [level.vents[0].x - 900.0] if not level.vents.is_empty() else []
	level.tip_texts = ["A vent throws you up. Hold a lean to flip."] if not level.vents.is_empty() else []
	var distance: float = level.finish_x - level.start_x
	level.gold_time = snappedf(distance / 690.0, 0.5)
	level.silver_time = snappedf(distance / 560.0, 0.5)
	level.bronze_time = snappedf(distance / 410.0, 0.5)
	return level


## The track of one rival. Shorter than a road, and only some have a volcano.
static func build_duel(rival: Rival) -> LevelData:
	var course := DailyCourse.new()
	course._road = ALWAYS_HARD if rival.is_dense else 1
	course._top_hardness = rival.hardness
	course._has_volcano = rival.has_volcano
	var level: LevelData = course._build("duel %s" % rival.id, rival.length)
	level.id = rival.level_id()
	level.title = "%s" % rival.title
	level.sky = rival.sky
	return level


static func road_id(number: int) -> StringName:
	return StringName("road_%d" % number)


static func today() -> String:
	return Time.get_date_string_from_system()


func _build(place: String, length: float) -> LevelData:
	_length = length
	_random.seed = hash("gravity rush " + place)
	_add_zone(-500.0, ROCK)
	var last: int = -1
	while _at.x < _length:
		_challenge = _at.x / _length
		var was_volcanic: bool = _is_volcanic
		_follow_volcano()
		if _is_volcanic and not was_volcanic:
			# Every volcano shows its two best pieces, the harmless one first.
			_vent_hop()
			_line(200.0)
			_gates.append(_at.x)
			_line(200.0)
			_lava_lake()
		elif _wants_speed_test():
			_speed_test()
		for i: int in PIECES_PER_GATE:
			last = _add_piece(last)
		if _gates.size() % MEGA_EVERY == 1:
			_mega_ramp()
		_line(200.0)
		_gates.append(_at.x)
		_line(200.0)
	var level := LevelData.new()
	level.finish_x = _gates[_gates.size() - 1] + 1200.0
	_line(4200.0)
	level.points = _points
	level.corners = _corners
	level.zones = _zones
	level.bridges = _bridges
	level.signs = _signs
	level.vents = _vents
	level.volcano = _volcano
	# The last gate would only double the finish.
	level.checkpoints = _gates.slice(0, -1)
	return level


## Adds one piece that differs from the last, and returns which.
func _add_piece(last: int) -> int:
	var pieces: Array[Callable] = [_hill, _rollers, _steps_up, _steps_down, _climb, _descent,
			_loose_ground, _twin_peaks, _long_jump]
	if _challenge > 0.04:
		pieces.append(_water_gap)
	if _is_volcanic:
		pieces.append(_vent_hop)
		pieces.append(_vent_hop)
	elif _challenge > 0.12:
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


## Never beside a mega ramp, and never before the first gate.
func _wants_speed_test() -> bool:
	if _gates.is_empty() or _gates.size() % MEGA_EVERY == 1:
		return false
	return _road >= ALWAYS_HARD or _gates.size() % 2 == 0


## 0 is the mildest speed piece, 1 the hardest.
func _hardness() -> float:
	if _top_hardness >= 0.0:
		return _top_hardness * (0.5 + 0.5 * _challenge)
	if _road == 0:
		return 0.8 * _challenge
	return 0.2 + 0.45 * minf((_road - 1) / 9.0, 1.0) + 0.35 * _challenge


## Swaps the ground at the edges of the volcanic stretch.
func _follow_volcano() -> void:
	var is_inside: bool = _has_volcano and _challenge >= VOLCANO_FROM and _challenge < VOLCANO_TO
	if is_inside == _is_volcanic:
		return
	_is_volcanic = is_inside
	_add_zone(_at.x, _ground())
	if is_inside:
		_volcano.x = _at.x
	_volcano.y = _at.x


func _ground() -> SurfaceType:
	return BASALT if _is_volcanic else ROCK


## What lies at the bottom of a gap.
func _pool() -> SurfaceType:
	return LAVA if _is_volcanic else WATER


## A piece that only speed can pass. A gate comes right before it, so a failure
## costs seconds. The kind always changes.
func _speed_test() -> void:
	if _is_volcanic and _random.randf() < 0.6:
		_lava_lake()
		return
	_last_test = (_last_test + _random.randi_range(1, 2)) % 3 if _last_test >= 0 else (
			_random.randi_range(0, 2))
	[_wall, _ravine, _bridge][_last_test].call()


## A run down for speed, then a wall of loose stone. The foot and the top are
## round, so it asks for speed and not for a perfect angle.
func _wall() -> void:
	var height: float = lerpf(290.0, 390.0, _hardness())
	_sign(_needed(WALL_SPEEDS, height))
	_line(420.0, 190.0)
	_line(340.0)
	_add_zone(_at.x, GRAVEL)
	var steepest: float = atan(WALL_SLOPE)
	for i: int in WALL_STEPS:
		_arc(WALL_FOOT, steepest * i / WALL_STEPS, steepest * (i + 1) / WALL_STEPS)
	var rest: float = height - (WALL_FOOT + WALL_TOP) * (1.0 - cos(steepest))
	_line(rest / WALL_SLOPE, -rest)
	for i: int in range(WALL_STEPS, 0, -1):
		_arc(-WALL_TOP, steepest * i / WALL_STEPS, steepest * (i - 1) / WALL_STEPS)
	_add_zone(_at.x, _ground())
	_line(420.0)


## A step along a circle from one angle to another. A negative radius bends down.
func _arc(radius: float, from: float, to: float) -> void:
	_line(radius * (sin(to) - sin(from)), radius * (cos(to) - cos(from)))


func _ravine() -> void:
	var width: float = lerpf(220.0, 410.0, _hardness())
	_sign(_needed(RAVINE_SPEEDS, width))
	_line(420.0, 170.0)
	_line(300.0)
	_line(320.0, -90.0)
	_corner()
	_line(1.0, RAVINE_DEPTH)
	_corner()
	_add_zone(_at.x, _pool())
	_line(width)
	_corner()
	_add_zone(_at.x, _ground())
	_line(1.0, -(RAVINE_DEPTH - 40.0))
	_corner()
	_line(220.0)
	_line(360.0, 50.0)
	_line(160.0)


## Planks that fall behind the rider, faster on harder tracks.
func _bridge() -> void:
	var pace: float = lerpf(400.0, 600.0, _hardness())
	var length: float = snappedf(lerpf(800.0, 1500.0, _hardness()), FallingBridge.PLANK)
	_sign(pace)
	_line(380.0, 130.0)
	_line(260.0)
	_corner()
	_bridges.append(Vector3(_at.x - 10.0, length, pace))
	_line(1.0, RAVINE_DEPTH)
	_corner()
	_add_zone(_at.x, _pool())
	_line(length - 22.0)
	_corner()
	_add_zone(_at.x, _ground())
	_line(1.0, -RAVINE_DEPTH)
	_corner()
	_line(420.0)


## A vent throws the bike over a lake of lava. The throw is always as high, so
## the speed decides how far it goes.
func _lava_lake() -> void:
	var width: float = lerpf(480.0, 860.0, _hardness())
	_sign((width + 240.0) / 1.6)
	_line(400.0, 150.0)
	_line(320.0)
	_vents.append(Vector2(_at.x, BIG_VENT))
	_line(120.0)
	_corner()
	_line(1.0, 300.0)
	_corner()
	_add_zone(_at.x, LAVA)
	_line(width)
	_corner()
	_add_zone(_at.x, _ground())
	_line(1.0, -240.0)
	_corner()
	_line(200.0)
	_line(620.0, 260.0)
	_line(420.0, 60.0)
	_line(200.0)


## A vent beside a long slope: a free throw into the air, for flips.
func _vent_hop() -> void:
	_line(360.0)
	_vents.append(Vector2(_at.x, SMALL_VENT))
	_line(240.0)
	_line(620.0, 250.0)
	_line(420.0, 60.0)
	_line(260.0)


func _sign(speed: float) -> void:
	_line(60.0)
	_signs.append(Vector2(_at.x, speed))
	_line(60.0)


## Reads the needed speed between two measured sizes.
func _needed(table: Array[Vector2], size: float) -> float:
	for i: int in range(1, table.size()):
		if size <= table[i].x or i == table.size() - 1:
			return remap(size, table[i - 1].x, table[i].x, table[i - 1].y, table[i].y)
	return table[0].y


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
	_add_zone(_at.x, _ground())


func _ice_flat() -> void:
	_line(180.0)
	_add_zone(_at.x, ICE)
	_line(_between(260.0, 420.0))
	_add_zone(_at.x, _ground())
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
	_add_zone(_at.x, _pool())
	_line(_between(190.0, 230.0 + 80.0 * _challenge))
	_corner()
	_add_zone(_at.x, _ground())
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
