class_name StuntRider
extends Autopilot
## A rider for stunt parks. It turns as many flips as it dares in each jump, and
## lets go in time for the landing.

const TICK: float = 1.0 / 240.0
## Seconds that the first and each further turn take, measured with the trail bike.
const FIRST_TURN: float = 0.95
const NEXT_TURN: float = 0.3
## Seconds between letting go and the landing.
const CATCH_TIME: float = 0.55

## The most turns it tries, from 0 up.
var greed: int = 1
## A person lets go up to this many seconds early or late.
var error: float = 0.0

var _turned: float = 0.0
var _goal: int = 0
var _slip: float = 0.0
var _random := RandomNumberGenerator.new()


func _init(session: GameSession) -> void:
	super(session)
	target_speed = 800.0
	max_speed = 1100.0


func lean() -> float:
	var bike: Motorcycle = _session.bike
	if bike.air_time < 0.05:
		_turned = 0.0
		_goal = -1
		_slip = _random.randf_range(-error, error)
		return super()
	_turned += bike.chassis.angular_velocity * TICK
	if _goal < 0:
		var left: float = _time_to_land()
		_goal = 0
		while _goal < greed and left > FIRST_TURN + NEXT_TURN * _goal + CATCH_TIME:
			_goal += 1
	if _goal == 0:
		return super()
	return -1.0 if _turned > -(TAU * _goal - 2.5 - _slip * 6.0) and _time_to_land() > CATCH_TIME + _slip else 0.0


func _time_to_land() -> float:
	var at: Vector2 = _session.bike.chassis.global_position
	var velocity: Vector2 = _session.bike.chassis.linear_velocity
	var seconds: float = 0.0
	while seconds < 5.0:
		seconds += 0.05
		var place: Vector2 = at + velocity * seconds + Vector2.DOWN * 550.0 * seconds * seconds
		if place.y > _session.terrain.height_at(place.x) - 70.0:
			break
	return seconds
