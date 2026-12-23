class_name FollowCamera
extends Camera2D
## Follows the bike, looks ahead along its motion, widens with speed, and
## shakes on impacts.

@export var follow_rate: float = 7.0
@export var look_ahead_time: float = 0.28
@export var max_look_ahead: Vector2 = Vector2(260, 120)
@export var look_ahead_rate: float = 2.5
@export var base_offset: Vector2 = Vector2(110, -60)
@export var near_zoom: float = 1.15
@export var far_zoom: float = 0.82
## Speed in pixels per second at which the camera reaches far_zoom.
@export var far_zoom_speed: float = 950.0
@export var zoom_rate: float = 1.6

## Largest shake in pixels, at full strength.
@export var max_shake: float = 14.0
@export var shake_fade: float = 2.4

var target: RigidBody2D

var _look_ahead: Vector2 = Vector2.ZERO
var _shake: float = 0.0
var _shake_time: float = 0.0


## Jumps to the target without smoothing, for starts and restarts.
func snap_to_target() -> void:
	_look_ahead = Vector2.ZERO
	_shake = 0.0
	offset = Vector2.ZERO
	global_position = target.global_position + base_offset
	zoom = Vector2.ONE * near_zoom


## Adds an impact from 0 to 1.
func shake(strength: float) -> void:
	_shake = clampf(maxf(_shake, strength), 0.0, 1.0)


func _process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	var velocity: Vector2 = target.linear_velocity
	var wanted: Vector2 = (velocity * look_ahead_time).clamp(-max_look_ahead, max_look_ahead)
	_look_ahead = _look_ahead.lerp(wanted, _weight(look_ahead_rate, delta))
	global_position = global_position.lerp(
			target.global_position + base_offset + _look_ahead, _weight(follow_rate, delta))
	var speed_ratio: float = clampf(velocity.length() / far_zoom_speed, 0.0, 1.0)
	var wanted_zoom: float = lerpf(near_zoom, far_zoom, speed_ratio)
	zoom = Vector2.ONE * lerpf(zoom.x, wanted_zoom, _weight(zoom_rate, delta))
	_update_shake(delta)


func _update_shake(delta: float) -> void:
	_shake = maxf(_shake - shake_fade * delta, 0.0)
	_shake_time += delta
	# Squared, so small knocks stay subtle.
	offset = Vector2(sin(_shake_time * 71.0), sin(_shake_time * 93.0 + 1.0)) \
			* max_shake * _shake * _shake


## Smoothing that behaves the same at every frame rate.
func _weight(rate: float, delta: float) -> float:
	return 1.0 - exp(-rate * delta)
