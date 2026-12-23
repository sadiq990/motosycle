class_name Haptics
extends RefCounted
## Short vibrations for events the player should feel. Does nothing on devices
## without a vibration motor.

const MIN_LANDING: float = 0.25

var is_enabled: bool = true


## `strength` is 0 to 1. Soft landings stay silent, so vibration keeps its meaning.
func landing(strength: float) -> void:
	if strength >= MIN_LANDING:
		_pulse(roundi(lerpf(15.0, 45.0, minf(strength, 1.0))), clampf(strength, 0.0, 1.0))


func crash() -> void:
	_pulse(120, 1.0)


func checkpoint() -> void:
	_pulse(25, 0.5)


func _pulse(milliseconds: int, strength: float) -> void:
	if is_enabled:
		_vibrate(milliseconds, strength)


func _vibrate(milliseconds: int, strength: float) -> void:
	Input.vibrate_handheld(milliseconds, strength)
