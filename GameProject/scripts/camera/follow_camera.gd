class_name FollowCamera
extends Camera2D
## Follows the bike, looks ahead along its motion, and widens with speed.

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

var target: RigidBody2D

var _look_ahead: Vector2 = Vector2.ZERO


## Jumps to the target without smoothing, for starts and restarts.
func snap_to_target() -> void:
	_look_ahead = Vector2.ZERO
	global_position = target.global_position + base_offset
	zoom = Vector2.ONE * near_zoom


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


## Smoothing that behaves the same at every frame rate.
func _weight(rate: float, delta: float) -> float:
	return 1.0 - exp(-rate * delta)
