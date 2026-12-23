extends SceneTree
## Headless physics tests. Runs every test, or only those named after `--`.
## Exit code 0 means every requested test finished and passed.
##
##   godot --headless --fixed-fps 60 --path GameProject --script res://tests/test_runner.gd

const TICKS: int = 240
const TESTS: PackedStringArray = [
	"settles_at_rest", "accelerates_without_flipping", "brakes_to_a_stop",
	"brake_holds_on_slope", "leans_in_air", "conserves_angular_momentum",
	"reports_landing", "survives_hard_landing", "crashes_on_head_contact",
	"frame_contact_is_not_a_crash", "restart_is_clean", "keyboard_controls_the_bike",
	"autopilot_rides_test_track"]

var _failures: int = 0
var _checks: int = 0
var _world: Node2D
var _bike_scene: PackedScene


func _initialize() -> void:
	await process_frame
	_bike_scene = load("res://scenes/bike/motorcycle.tscn")
	var requested: PackedStringArray = OS.get_cmdline_user_args()
	if requested.is_empty():
		requested = TESTS
	for test: String in requested:
		_world = Node2D.new()
		root.add_child(_world)
		var finished: Variant = await call("_test_" + test)
		if finished != true:
			_failures += 1
			printerr("FAIL %s: did not finish" % test)
		_world.queue_free()
		await process_frame
	print("Results: %d checks, %d failed" % [_checks, _failures])
	quit(1 if _failures > 0 or _checks == 0 else 0)


func _test_settles_at_rest() -> bool:
	var bike: Motorcycle = _spawn_on_flat()
	await _seconds(3.0)
	_check("both wheels touch", bike.rear_wheel.is_grounded and bike.front_wheel.is_grounded)
	_check_range("resting speed", bike.chassis.linear_velocity.length(), 0.0, 2.0)
	_check_range("resting angle deg", bike.chassis.rotation_degrees, -5.0, 5.0)
	_check_range("rear sag ratio", bike.rear_wheel.compression / bike.rear_wheel.travel, 0.1, 0.45)
	_check_range("front sag ratio", bike.front_wheel.compression / bike.front_wheel.travel, 0.1, 0.45)
	return true


func _test_accelerates_without_flipping() -> bool:
	var bike: Motorcycle = _spawn_on_flat()
	await _seconds(1.0)
	bike.set_controls(1.0, 0.0, 0.0)
	var steepest: float = 0.0
	for i: int in 3 * TICKS:
		await physics_frame
		steepest = minf(steepest, bike.chassis.rotation_degrees)
		if i == TICKS:
			_check_range("speed after 1 s", bike.forward_speed(), 350.0, 900.0)
	_check_range("speed after 3 s", bike.forward_speed(), 750.0, 1100.0)
	_check_range("largest wheelie deg", steepest, -35.0, 0.0)
	_check("did not crash", not bike.is_crashed)
	return true


func _test_brakes_to_a_stop() -> bool:
	var bike: Motorcycle = _spawn_on_flat()
	await _seconds(0.5)
	bike.set_controls(1.0, 0.0, 0.0)
	await _seconds(2.0)
	var start: float = bike.chassis.global_position.x
	bike.set_controls(0.0, 1.0, 0.0)
	await _seconds(2.5)
	_check_range("speed after braking", bike.chassis.linear_velocity.length(), 0.0, 8.0)
	_check_range("braking distance", bike.chassis.global_position.x - start, 100.0, 900.0)
	_check("did not go over the bars", not bike.is_crashed)
	return true


func _test_brake_holds_on_slope() -> bool:
	_add_ground([Vector2(-3000, 1050), Vector2(3000, -1050)])
	var bike: Motorcycle = _spawn(Vector2(0, -90))
	bike.rotation = Vector2(3000, -1050).angle()
	bike.set_controls(0.0, 1.0, 0.0)
	await _seconds(1.5)
	var start: Vector2 = bike.chassis.global_position
	await _seconds(2.0)
	_check_range("creep in 2 s", start.distance_to(bike.chassis.global_position), 0.0, 12.0)
	return true


func _test_leans_in_air() -> bool:
	for direction: float in [-1.0, 1.0]:
		var bike: Motorcycle = _spawn(Vector2(direction * 1000.0, 0))
		bike.set_controls(0.0, 0.0, direction)
		await _seconds(0.5)
		_check_range("rotation for lean %d" % int(direction),
				bike.chassis.angular_velocity * direction, 1.5, 6.0)
	return true


## With drag off, spinning up the wheel must rotate the chassis the other way
## and leave the total angular momentum of the three bodies unchanged.
func _test_conserves_angular_momentum() -> bool:
	var bike: Motorcycle = _spawn(Vector2.ZERO, func(tuning: BikeTuning) -> void:
		tuning.air_rotation_drag = 0.0
		tuning.aero_drag = 0.0)
	await _seconds(0.5)
	var before: float = _angular_momentum(bike)
	bike.set_controls(1.0, 0.0, 0.0)
	await _seconds(0.7)
	_check("throttle pitches the nose up", bike.chassis.angular_velocity < -0.1)
	var wheel_share: float = absf(bike.rear_wheel.angular_velocity * bike.rear_wheel.inertia)
	_check_range("momentum drift ratio",
			absf(_angular_momentum(bike) - before) / wheel_share, 0.0, 0.1)
	return true


func _test_reports_landing() -> bool:
	_add_flat_ground()
	var bike: Motorcycle = _spawn(Vector2(0, -380))
	var landings: Array[Vector2] = []
	bike.landed.connect(func(speed: float, time: float) -> void: landings.append(Vector2(speed, time)))
	await _seconds(2.5)
	_check("landed at least once", not landings.is_empty())
	if not landings.is_empty():
		# A 300 px fall under 1100 px/s2 takes 0.74 s and ends at 812 px/s.
		_check_range("impact speed", landings[0].x, 740.0, 860.0)
		_check_range("air time", landings[0].y, 0.66, 0.8)
	_check("survived", not bike.is_crashed)
	return true


func _test_survives_hard_landing() -> bool:
	_add_flat_ground()
	var bike: Motorcycle = _spawn(Vector2(0, -1500))
	for body: RigidBody2D in [bike.chassis, bike.rear_wheel, bike.front_wheel]:
		body.linear_velocity.x = 900.0
	var deepest: float = -INF
	var separation: float = 0.0
	for i: int in 4 * TICKS:
		await physics_frame
		deepest = maxf(deepest, maxf(
				bike.rear_wheel.global_position.y, bike.front_wheel.global_position.y))
		separation = maxf(separation, _joint_error(bike))
	_check_range("deepest axle, ground at 0", deepest, -40.0, 0.0)
	_check_range("joint error px", separation, 0.0, 14.0)
	_check("state is finite", bike.chassis.global_position.is_finite())
	return true


func _test_crashes_on_head_contact() -> bool:
	_add_flat_ground()
	var bike: Motorcycle = _spawn(Vector2(0, -200), Callable(), PI)
	var count: Array[int] = [0]
	bike.crashed.connect(func() -> void: count[0] += 1)
	await _seconds(2.0)
	_check("crashed exactly once", count[0] == 1)
	bike.set_controls(1.0, 0.0, 0.0)
	_check("controls are cut", is_zero_approx(bike.throttle))
	return true


## Straddling a sharp crest rests the frame on the ground without a crash.
func _test_frame_contact_is_not_a_crash() -> bool:
	_add_ground([Vector2(-2000, 0), Vector2(-45, 0), Vector2(0, -64), Vector2(45, 0), Vector2(2000, 0)])
	var bike: Motorcycle = _spawn(Vector2(0, -110))
	var frame_touched: bool = false
	for i: int in TICKS:
		await physics_frame
		frame_touched = frame_touched or bike.chassis.get_contact_count() > 0
	_check("frame touched the crest", frame_touched)
	_check("no crash", not bike.is_crashed)
	return true


func _test_restart_is_clean() -> bool:
	var session: GameSession = load("res://scenes/main.tscn").instantiate()
	_world.add_child(session)
	await _seconds(1.0)
	var rest: Vector2 = session.bike.chassis.global_position
	for attempt: int in 20:
		Input.action_press(&"ride_accelerate")
		await _seconds(0.4)
		session.bike.crash()
		Input.action_release(&"ride_accelerate")
		session.restart()
		await physics_frame
	await _seconds(1.0)
	_check_range("position after 20 restarts",
			rest.distance_to(session.bike.chassis.global_position), 0.0, 1.0)
	_check("clock reset", is_zero_approx(session.elapsed))
	_check("ready to ride", not session.bike.is_crashed)
	_check("one bike in the scene", session.find_children("*", "Motorcycle", false, false).size() == 1)
	return true


## Sends real key events through the input map to the bike.
func _test_keyboard_controls_the_bike() -> bool:
	var session: GameSession = load("res://scenes/main.tscn").instantiate()
	_world.add_child(session)
	await _seconds(0.5)
	_send_key(KEY_UP, true)
	_send_key(KEY_LEFT, true)
	await _seconds(0.1)
	_check("Up opens the throttle", is_equal_approx(session.bike.throttle, 1.0))
	_check("Left leans back", is_equal_approx(session.bike.lean, -1.0))
	_send_key(KEY_UP, false)
	_send_key(KEY_LEFT, false)
	_send_key(KEY_DOWN, true)
	_send_key(KEY_RIGHT, true)
	await _seconds(0.1)
	_check("Down brakes", is_equal_approx(session.bike.brake, 1.0))
	_check("Right leans forward", is_equal_approx(session.bike.lean, 1.0))
	_check("released throttle closes", is_zero_approx(session.bike.throttle))
	_send_key(KEY_DOWN, false)
	_send_key(KEY_RIGHT, false)
	var old_bike: Motorcycle = session.bike
	_send_key(KEY_R, true)
	_send_key(KEY_R, false)
	await _seconds(0.1)
	_check("R restarts", session.bike != old_bike)
	return true


## A simple rider that matches the slope ahead must be able to finish.
func _test_autopilot_rides_test_track() -> bool:
	var session: GameSession = load("res://scenes/main.tscn").instantiate()
	_world.add_child(session)
	await _seconds(0.5)
	session.set_physics_process(false)
	var bike: Motorcycle = session.bike
	var autopilot := Autopilot.new(session.terrain.surface)
	var error: float = 0.0
	var air: float = 0.0
	var ticks: int = 0
	while ticks < 45 * TICKS and not bike.is_crashed and bike.chassis.global_position.x < 7600.0:
		autopilot.steer(bike)
		await physics_frame
		ticks += 1
		error = maxf(error, _joint_error(bike))
		air = maxf(air, bike.air_time)
	print("INFO autopilot x=%.3f time=%.3fs longest air=%.2fs" % [
			bike.chassis.global_position.x, float(ticks) / TICKS, air])
	_check("reached the end", bike.chassis.global_position.x >= 7600.0)
	_check("did not crash", not bike.is_crashed)
	_check_range("longest jump s", air, 0.3, 2.0)
	_check_range("joint error px", error, 0.0, 14.0)
	return true


func _spawn_on_flat() -> Motorcycle:
	_add_flat_ground()
	return _spawn(Vector2(0, -82))


func _spawn(at: Vector2, adjust: Callable = Callable(), angle: float = 0.0) -> Motorcycle:
	var bike: Motorcycle = _bike_scene.instantiate()
	if adjust.is_valid():
		bike.tuning = bike.tuning.duplicate()
		adjust.call(bike.tuning)
	bike.position = at
	bike.rotation = angle
	_world.add_child(bike)
	return bike


func _add_flat_ground() -> void:
	_add_ground([Vector2(-20000, 0), Vector2(20000, 0)])


func _add_ground(points: PackedVector2Array) -> void:
	var body := StaticBody2D.new()
	var shape := ConcavePolygonShape2D.new()
	var segments: PackedVector2Array = []
	for i: int in points.size() - 1:
		segments.append_array([points[i], points[i + 1]])
	shape.segments = segments
	var collision := CollisionShape2D.new()
	collision.shape = shape
	body.add_child(collision)
	body.physics_material_override = PhysicsMaterial.new()
	body.physics_material_override.friction = 1.2
	_world.add_child(body)


## Largest distance of either axle from its suspension line, including the stops.
func _joint_error(bike: Motorcycle) -> float:
	return maxf(
			_axle_error(bike, "RearSuspension", bike.rear_wheel),
			_axle_error(bike, "FrontSuspension", bike.front_wheel))


func _axle_error(bike: Motorcycle, joint_name: String, wheel: BikeWheel) -> float:
	var joint: GrooveJoint2D = bike.chassis.get_node(joint_name)
	var local: Vector2 = joint.global_transform.affine_inverse() * wheel.global_position
	return local.distance_to(Vector2(0.0, clampf(local.y, 0.0, joint.length)))


func _angular_momentum(bike: Motorcycle) -> float:
	var bodies: Array[RigidBody2D] = [bike.chassis, bike.rear_wheel, bike.front_wheel]
	var mass: float = 0.0
	var centre := Vector2.ZERO
	var velocity := Vector2.ZERO
	for body: RigidBody2D in bodies:
		mass += body.mass
		centre += body.global_position * body.mass
		velocity += body.linear_velocity * body.mass
	centre /= mass
	velocity /= mass
	var total: float = 0.0
	for body: RigidBody2D in bodies:
		total += body.inertia * body.angular_velocity
		total += body.mass * (body.global_position - centre).cross(body.linear_velocity - velocity)
	return total


func _send_key(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.keycode = key
	event.pressed = pressed
	Input.parse_input_event(event)


func _seconds(duration: float) -> void:
	for i: int in roundi(duration * TICKS):
		await physics_frame


func _check(label: String, passed: bool) -> void:
	_checks += 1
	if not passed:
		_failures += 1
	print("%s %s" % ["ok  " if passed else "FAIL", label])


func _check_range(label: String, value: float, low: float, high: float) -> void:
	_check("%s = %.3f (%.3f to %.3f)" % [label, value, low, high], value >= low and value <= high)
