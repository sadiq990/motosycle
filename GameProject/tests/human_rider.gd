class_name HumanRider
extends PlayerInput
## A rider with human faults: it sees everything late, presses fully or not at
## all, and holds each press for a while. Call advance() once per physics tick.

enum Habit { BALANCE, HOLD_BACK, HOLD_FORWARD, BRAKE }

const TICKS: int = 240
const REACTION: int = roundi(0.22 * TICKS)
const SHORTEST_PRESS: int = roundi(0.15 * TICKS)
const NOTICED: float = 0.22
const DOWNHILL: float = 0.2

var speed: float = 700.0
var habit: Habit = Habit.BALANCE

var _session: GameSession
var _seen: PackedFloat32Array = []
var _pressed: float = 0.0
var _wait: int = 0


func _init(session: GameSession) -> void:
	_session = session


func advance() -> void:
	var chassis: BikeChassis = _session.bike.chassis
	var ahead: float = chassis.global_position.x + 40.0 + maxf(chassis.linear_velocity.x, 0.0) * 0.12
	_seen.append(wrapf(_session.terrain.angle_at(ahead) - chassis.rotation, -PI, PI))
	if _seen.size() > REACTION:
		_seen.remove_at(0)
	_wait -= 1
	if _wait > 0:
		return
	var wanted: float = signf(_seen[0]) if absf(_seen[0]) > NOTICED else 0.0
	if _is_downhill() and habit == Habit.HOLD_BACK:
		wanted = -1.0
	elif _is_downhill() and habit == Habit.HOLD_FORWARD:
		wanted = 1.0
	if wanted != _pressed:
		_wait = SHORTEST_PRESS
	_pressed = wanted


func throttle() -> float:
	if habit == Habit.BRAKE and _is_downhill():
		return 0.0
	return 1.0 if _session.bike.chassis.linear_velocity.x < speed else 0.0


func brake() -> float:
	return 1.0 if (habit == Habit.BRAKE and _is_downhill()
			and _session.bike.chassis.linear_velocity.x > 250.0) else 0.0


func lean() -> float:
	return _pressed


func _is_downhill() -> bool:
	return _session.terrain.angle_at(_session.bike.chassis.global_position.x) > DOWNHILL
