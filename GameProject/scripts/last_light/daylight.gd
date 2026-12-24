class_name Daylight
extends RefCounted
## The light left in a Last Light ride. It runs out by itself; gates and tricks
## bring some back, and gates bring less the farther the ride goes.

const START: float = 16.0
## More light than this is wasted, so nobody can save up for the whole ride.
const MOST: float = 24.0
## Speed in pixels per second that just keeps up with the gates, at the start
## and at the end of the track.
const FIRST_PACE: float = 520.0
const LAST_PACE: float = 1000.0
## Share of the track where the pace stops rising.
const PACE_RISE: float = 0.4
const POINTS_PER_SECOND: float = 250.0

var left: float = START


func reset() -> void:
	left = START


func spend(seconds: float) -> void:
	left = maxf(left - seconds, 0.0)


func is_out() -> bool:
	return left <= 0.0


## Returns the seconds gained. `along` is the share of the track behind the gate.
func pass_gate(distance: float, along: float) -> float:
	return _add(distance / lerpf(FIRST_PACE, LAST_PACE, minf(along / PACE_RISE, 1.0)))


func reward_trick(points: int) -> float:
	return _add(points / POINTS_PER_SECOND)


func _add(seconds: float) -> float:
	var before: float = left
	left = minf(left + seconds, MOST)
	return left - before
