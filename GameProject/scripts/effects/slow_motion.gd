class_name SlowMotion
extends Node
## Stretches one moment, such as a crash, and then gives normal speed back.
## Only used once the bike has crashed, so it never changes how the bike rides.

const SLOWEST: float = 0.22
## Real seconds at the slowest speed, and on the way back.
const HOLD: float = 0.3
const RETURN: float = 0.35

var _left: float = 0.0


func start() -> void:
	_left = HOLD + RETURN
	Engine.time_scale = SLOWEST


func stop() -> void:
	_left = 0.0
	Engine.time_scale = 1.0


func _process(delta: float) -> void:
	if _left <= 0.0:
		return
	# Undo the scale, so the effect is timed in real seconds.
	_left -= delta / Engine.time_scale
	Engine.time_scale = lerpf(1.0, SLOWEST, clampf(_left / RETURN, 0.0, 1.0))


func _exit_tree() -> void:
	stop()
