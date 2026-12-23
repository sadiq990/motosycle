class_name Autopilot
extends RefCounted
## A simple rider for tests. It holds a target speed and leans to match the
## slope just ahead. If it can finish a track, the track is possible.

const TARGET_SPEED: float = 620.0
const MAX_SPEED: float = 800.0

var _surface: PackedVector2Array


func _init(surface: PackedVector2Array) -> void:
	_surface = surface


func steer(bike: Motorcycle) -> void:
	var speed: float = bike.chassis.linear_velocity.x
	var ahead: float = bike.chassis.global_position.x + 60.0 + maxf(speed, 0.0) * 0.15
	var slope: float = Vector2(120.0, _height(ahead + 60.0) - _height(ahead - 60.0)).angle()
	var error: float = wrapf(slope - bike.chassis.rotation, -PI, PI)
	bike.set_controls(
			1.0 if speed < TARGET_SPEED else 0.0,
			1.0 if speed > MAX_SPEED else 0.0,
			clampf(error * 2.5 - bike.chassis.angular_velocity * 0.45, -1.0, 1.0))


func _height(x: float) -> float:
	var index: int = clampi(_surface.bsearch(Vector2(x, -INF)), 1, _surface.size() - 1)
	var a: Vector2 = _surface[index - 1]
	var b: Vector2 = _surface[index]
	return lerpf(a.y, b.y, clampf(inverse_lerp(a.x, b.x, x), 0.0, 1.0))
