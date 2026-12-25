class_name RidingLesson
extends RefCounted
## One thing to try during a ride. It stays on screen until the player has done
## it, because a text that vanishes by itself teaches nobody who missed it.

## Stands for either lean, where both directions are right.
const LEAN: StringName = &"lean"
## Holding the control this long in total counts as understood.
const HOLD_TIME: float = 0.5

var text: String = ""
## The input action to try, LEAN, or empty while there is no lesson.
var control: StringName = &""

var _held: float = 0.0


func start(new_text: String, new_control: StringName) -> void:
	text = new_text
	control = new_control
	_held = 0.0


func stop() -> void:
	control = &""


func is_active() -> bool:
	return not control.is_empty()


## Returns true in the tick in which the player has done it.
func advance(delta: float, rider: PlayerInput) -> bool:
	if not is_active() or not _is_held(rider):
		return false
	_held += delta
	if _held < HOLD_TIME:
		return false
	stop()
	return true


func _is_held(rider: PlayerInput) -> bool:
	match control:
		&"ride_accelerate":
			return rider.throttle() > 0.0
		&"ride_brake":
			return rider.brake() > 0.0
		&"ride_lean_back":
			return rider.lean() < 0.0
		&"ride_lean_forward":
			return rider.lean() > 0.0
		LEAN:
			return not is_zero_approx(rider.lean())
	return false


## The key for a control, for players without touch pads.
static func key_name(action: StringName) -> String:
	return {&"ride_accelerate": "Up", &"ride_brake": "Down", &"ride_lean_back": "Left",
			&"ride_lean_forward": "Right", LEAN: "Left or Right"}.get(action, "")
