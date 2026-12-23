class_name Autopilot
extends PlayerInput
## A simple rider for tests. It holds a target speed and leans to match the
## solid ground just ahead, including ramps and ledges. If it can finish a
## track, the track is possible.

var target_speed: float = 620.0
var max_speed: float = 800.0

var _session: GameSession


func _init(session: GameSession) -> void:
	_session = session


func throttle() -> float:
	return 1.0 if _speed() < target_speed else 0.0


func brake() -> float:
	return 1.0 if _speed() > max_speed else 0.0


func lean() -> float:
	var chassis: BikeChassis = _session.bike.chassis
	var ahead: float = chassis.global_position.x + 60.0 + maxf(_speed(), 0.0) * 0.15
	var slope: float = Vector2(120.0, _height(ahead + 60.0) - _height(ahead - 60.0)).angle()
	var error: float = wrapf(slope - chassis.rotation, -PI, PI)
	return clampf(error * 2.5 - chassis.angular_velocity * 0.45, -1.0, 1.0)


func _speed() -> float:
	return _session.bike.chassis.linear_velocity.x


func _height(x: float) -> float:
	var ground: float = _session.terrain.height_at(x)
	var query := PhysicsRayQueryParameters2D.create(
			Vector2(x, ground - 120.0), Vector2(x, ground + 10.0), 1)
	var hit: Dictionary = _session.get_world_2d().direct_space_state.intersect_ray(query)
	return ground if hit.is_empty() else (hit["position"] as Vector2).y
