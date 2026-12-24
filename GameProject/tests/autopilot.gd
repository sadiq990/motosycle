class_name Autopilot
extends PlayerInput
## A simple rider for tests. It holds a target speed and leans to match the
## solid ground just ahead, including ramps and ledges. If it can finish a
## track, the track is possible.

var target_speed: float = 620.0
var max_speed: float = 800.0
## Optional pairs of distance and target speed, for levels that ask for speed
## control. Each applies until the next. The rider brakes 60 px/s above it.
var plan: PackedVector2Array = []

var _session: GameSession


func _init(session: GameSession) -> void:
	_session = session


func throttle() -> float:
	return 1.0 if _speed() < _wanted_speed() else 0.0


func brake() -> float:
	var limit: float = max_speed if plan.is_empty() else _wanted_speed() + 60.0
	return 1.0 if _speed() > limit else 0.0


func lean() -> float:
	# Slowed by a step: lift the front wheel onto it.
	if _speed() < 150.0 and _session.bike.chassis.rotation > -0.45 and _is_blocked():
		return -1.0
	var chassis: BikeChassis = _session.bike.chassis
	var ahead: float = chassis.global_position.x + 60.0 + maxf(_speed(), 0.0) * 0.15
	var slope: float = Vector2(120.0, _height(ahead + 60.0) - _height(ahead - 60.0)).angle()
	var error: float = wrapf(slope - chassis.rotation, -PI, PI)
	return clampf(error * 2.5 - chassis.angular_velocity * 0.45, -1.0, 1.0)


func _wanted_speed() -> float:
	var wanted: float = target_speed
	for step: Vector2 in plan:
		if _session.bike.chassis.global_position.x >= step.x:
			wanted = step.y
	return wanted


func _speed() -> float:
	return _session.bike.chassis.linear_velocity.x


## A step just ahead that the front wheel is still too low for.
func _is_blocked() -> bool:
	var wheel: BikeWheel = _session.bike.front_wheel
	var axle: Vector2 = wheel.global_position
	var top: float = _height(axle.x + wheel.radius + 6.0)
	return top < _height(axle.x) - 12.0 and axle.y + wheel.radius > top + 4.0


func _height(x: float) -> float:
	var ground: float = _session.terrain.height_at(x)
	# A bridge hangs far above the water that counts as its ground.
	var above: float = 120.0
	for bridge: Vector3 in _session.level.bridges:
		if x > bridge.x and x < bridge.x + bridge.y:
			above = 600.0
	var query := PhysicsRayQueryParameters2D.create(
			Vector2(x, ground - above), Vector2(x, ground + 10.0), 1)
	var hit: Dictionary = _session.get_world_2d().direct_space_state.intersect_ray(query)
	return ground if hit.is_empty() else (hit["position"] as Vector2).y
