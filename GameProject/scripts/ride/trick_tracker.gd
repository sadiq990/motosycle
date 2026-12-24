class_name TrickTracker
extends RefCounted
## Recognizes flips, big air, and wheelies, and keeps the style score.
## It only reads the bike. A trick counts once the rider has survived it.

signal trick_landed(title: String, points: int)
## Another full turn in this jump, with what the turns are worth once landed.
signal flip_turned(count: int, points: int)

const FLIP_POINTS: int = 500
## A flip counts from here on, because ramps and landings are not level.
const FLIP_ANGLE: float = deg_to_rad(290.0)
const BIG_AIR_TIME: float = 0.9
const WHEELIE_TIME: float = 1.0
const WHEELIE_ANGLE: float = 0.14
const WHEELIE_SPEED: float = 120.0
const POINTS_PER_SECOND: float = 100.0
## Seconds without a crash after landing before the points are given.
const SETTLE_TIME: float = 0.35
## Tricks closer together than this multiply.
const CHAIN_TIME: float = 4.0
const MAX_CHAIN: int = 5
## A bump that lifts the wheel for less than this does not end a wheelie.
const BUMP_TIME: float = 0.12

var score: int = 0
## The best of this ride. Only what was landed counts.
var best_flips: int = 0
var best_wheelie: float = 0.0
var best_chain: int = 0

var _checkpoint_score: int = 0
var _air: float = 0.0
var _turned: float = 0.0
var _flips: int = 0
var _wheelie: float = 0.0
var _wheelie_gap: float = 0.0
var _titles: PackedStringArray = []
var _points: int = 0
var _pending_flips: int = 0
var _pending_wheelie: float = 0.0
var _settle: float = 0.0
var _chain: int = 0
var _since_trick: float = INF


## Starts the level over.
func reset() -> void:
	score = 0
	_checkpoint_score = 0
	best_flips = 0
	best_wheelie = 0.0
	best_chain = 0
	forget_ride()


## How many tricks in a row the last one made.
func chain() -> int:
	return _chain


func save_checkpoint() -> void:
	_checkpoint_score = score


## Points since the checkpoint are lost, so repeating a stretch earns nothing.
func return_to_checkpoint() -> void:
	score = _checkpoint_score
	forget_ride()


## Clears everything in progress, for a new bike.
func forget_ride() -> void:
	_air = 0.0
	_turned = 0.0
	_flips = 0
	_wheelie = 0.0
	_wheelie_gap = 0.0
	_titles.clear()
	_points = 0
	_pending_flips = 0
	_pending_wheelie = 0.0
	_chain = 0
	_since_trick = INF


func advance(bike: Motorcycle, delta: float) -> void:
	if bike.is_crashed:
		forget_ride()
		return
	_since_trick += delta
	_follow_air(bike, delta)
	_follow_wheelie(bike, delta)
	if _points > 0 and _air == 0.0:
		_settle -= delta
		if _settle <= 0.0:
			_award()


## Gives what is already landed, for a finish right after a trick.
func finish(bike: Motorcycle) -> void:
	if not bike.is_crashed and _wheelie >= WHEELIE_TIME:
		_end_wheelie()
	if not bike.is_crashed and _points > 0:
		_award()


func _follow_air(bike: Motorcycle, delta: float) -> void:
	if not (bike.rear_wheel.is_grounded or bike.front_wheel.is_grounded):
		_air += delta
		_turned += bike.chassis.angular_velocity * delta
		var count: int = floori((absf(_turned) + TAU - FLIP_ANGLE) / TAU)
		if count > _flips:
			_flips = count
			flip_turned.emit(count, flip_points(count))
		return
	if _air == 0.0:
		return
	var flips: int = floori((absf(_turned) + TAU - FLIP_ANGLE) / TAU)
	if flips > 0:
		_pending_flips = maxi(_pending_flips, flips)
		_add(flip_title(flips, _turned < 0.0), flip_points(flips))
	if _air >= BIG_AIR_TIME:
		# A flip already says that the jump was big, so only the points are added.
		_add("" if flips > 0 else "Big air %.1f s" % _air, roundi(_air * POINTS_PER_SECOND / 10.0) * 10)
	_air = 0.0
	_turned = 0.0
	_flips = 0


## Each further turn is worth more than the one before: 500, 2000, 4500, 8000.
static func flip_points(count: int) -> int:
	return FLIP_POINTS * count * count


static func flip_title(count: int, is_back: bool) -> String:
	var kind: String = "backflip" if is_back else "front flip"
	if count > 4:
		return "%d turns %s" % [count, kind]
	return (["", "double ", "triple ", "quadruple "][count - 1] + kind).capitalize()


func _follow_wheelie(bike: Motorcycle, delta: float) -> void:
	if (bike.rear_wheel.is_grounded and not bike.front_wheel.is_grounded
			and bike.nose_up() > WHEELIE_ANGLE and bike.forward_speed() > WHEELIE_SPEED):
		_wheelie += delta
		_wheelie_gap = 0.0
		return
	_wheelie_gap += delta
	if _wheelie > 0.0 and _wheelie_gap > BUMP_TIME:
		if _wheelie >= WHEELIE_TIME:
			_end_wheelie()
		_wheelie = 0.0


func _end_wheelie() -> void:
	_pending_wheelie = maxf(_pending_wheelie, _wheelie)
	_add("Wheelie %.1f s" % _wheelie, roundi(_wheelie * POINTS_PER_SECOND / 10.0) * 10)
	_wheelie = 0.0


func _add(title: String, points: int) -> void:
	if not title.is_empty():
		_titles.append(title)
	_points += points
	_settle = SETTLE_TIME


func _award() -> void:
	_chain = mini(_chain + 1, MAX_CHAIN) if _since_trick < CHAIN_TIME else 1
	_since_trick = 0.0
	var title: String = " + ".join(_titles)
	if _chain > 1:
		title += " x%d" % _chain
	var points: int = _points * _chain
	score += points
	best_flips = maxi(best_flips, _pending_flips)
	best_wheelie = maxf(best_wheelie, _pending_wheelie)
	best_chain = maxi(best_chain, _chain)
	_pending_flips = 0
	_pending_wheelie = 0.0
	_titles.clear()
	_points = 0
	trick_landed.emit(title, points)
