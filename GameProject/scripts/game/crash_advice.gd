class_name CrashAdvice
extends RefCounted
## Says in one line why a ride ended and what to do about it. It returns an
## empty text when the cause is not clear, because wrong advice is worse than none.

## A crash this soon after a landing belongs to the jump.
const LANDING_TIME: float = 0.35
## A board explains a crash up to this far behind it.
const BOARD_REACH: float = 2200.0
## Less than this below the speed on the board is not the reason, in px/s.
const BOARD_SLACK: float = 25.0
const SPIN: float = 5.0
const TILT: float = 0.5


## `board` is the last speed board as distance and speed, or zero, and
## `board_speed` how fast the bike passed it. `ground_time` is the time since the
## last jump.
static func explain(bike: Motorcycle, slope: float, ground_time: float, board: Vector2,
		board_speed: float, is_snowy: bool) -> String:
	match bike.crash_cause:
		&"chase":
			return ("The avalanche caught you. Keep moving, most of all downhill." if is_snowy
					else "The lava caught you. Keep moving.")
		&"rock":
			return "A rock hit you. Pass early, or brake and let it fall."
	var past: float = bike.chassis.global_position.x - board.x
	if board.y > 0.0 and past < BOARD_REACH and board_speed < board.y - BOARD_SLACK:
		return "Too slow: %d km/h at the board that asks for %d." % [
				_kmh(board_speed), _kmh(board.y)]
	if bike.crash_cause == &"liquid" or bike.crash_cause == &"fall":
		return "You fell short. Bring more speed."
	if (absf(bike.chassis.angular_velocity) > SPIN and absf(bike.rider_lean) > 0.5
			and ground_time < LANDING_TIME):
		return "Let go of the lean earlier to land a flip."
	var tilt: float = wrapf(bike.chassis.global_rotation - slope, -PI, PI)
	if absf(tilt) < TILT:
		return ""
	if ground_time < LANDING_TIME:
		return ("The front came down first. Lean back in the air." if tilt > 0.0
				else "The back came down first. Lean forward in the air.")
	return ("You went over the front. Lean back, and brake gently." if tilt > 0.0
			else "The front rose too far. Lean forward on climbs.")


static func _kmh(speed: float) -> int:
	return roundi(speed / Hud.PIXELS_PER_METRE * 3.6)
