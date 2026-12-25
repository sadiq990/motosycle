extends SceneTree
## Long-run checks that are too slow for the normal suite.
##
##   godot --headless --fixed-fps 60 --path GameProject --script res://tests/soak.gd -- wild <level id> [seconds] [seed]
##   godot --headless --fixed-fps 60 --path GameProject --script res://tests/soak.gd -- memory
##
## "wild" presses random controls and checks that the physics never breaks.
## "memory" opens every level over and over and checks that nothing piles up.

const TICKS: int = 240
const ROUNDS: int = 6
## How far below the drawn ground an axle may be before it counts as tunneling.
const MAX_SINK: float = 6.0
const MAX_JOINT_ERROR: float = 20.0

var _problems: PackedStringArray = []


func _initialize() -> void:
	await process_frame
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	if arguments[0] == "memory":
		await _check_memory()
	else:
		await _ride_wildly(arguments[1], float(arguments[2]) if arguments.size() > 2 else 60.0,
				int(arguments[3]) if arguments.size() > 3 else 1)
	for problem: String in _problems:
		printerr("FAIL ", problem)
	print("SOAK %s: %s" % [" ".join(arguments), "ok" if _problems.is_empty() else "FAILED"])
	for i: int in 10:
		OS.delay_msec(20)
		await process_frame
	quit(0 if _problems.is_empty() else 1)


func _ride_wildly(id: String, seconds: float, seed_value: int) -> void:
	var session: GameSession = load("res://scenes/main.tscn").instantiate()
	if id == "last_light":
		session.level = DailyCourse.build("2027-05-01")
		session.daylight = Daylight.new()
	elif id.begins_with("road_"):
		session.level = DailyCourse.build_road(int(id.trim_prefix("road_")))
		session.is_journey = true
	else:
		session.level = load("res://levels/%s.tres" % id)
	session.settings_path = "user://soak_%d.cfg" % OS.get_process_id()
	root.add_child(session)
	var rider := WildRider.new(session, seed_value)
	session.rider = rider
	var crashes: int = 0
	var deepest: float = 0.0
	var worst_joint: float = 0.0
	var fastest: float = 0.0
	var wait: int = 0
	for tick: int in int(seconds * TICKS):
		await physics_frame
		rider.advance()
		var bike: Motorcycle = session.bike
		if not (bike.chassis.global_position.is_finite() and bike.chassis.linear_velocity.is_finite()):
			_problems.append("%s: position is not a number at tick %d" % [id, tick])
			return
		fastest = maxf(fastest, bike.chassis.linear_velocity.length())
		for wheel: BikeWheel in [bike.rear_wheel, bike.front_wheel]:
			var at: Vector2 = wheel.global_position
			deepest = maxf(deepest, at.y - session.terrain.height_at(at.x))
		worst_joint = maxf(worst_joint, _joint_error(bike))
		if bike.is_crashed or session.is_finished:
			wait += 1
			# Retry at different moments, including at once.
			if wait > (crashes * 37) % 200:
				wait = 0
				crashes += 1
				session.retry()
	print("INFO %s: %d attempts, fastest %.0f px/s, axle below ground %.1f px, joint error %.1f px" % [
			id, crashes + 1, fastest, deepest, worst_joint])
	if deepest > MAX_SINK:
		_problems.append("%s: a wheel went %.1f px into the ground" % [id, deepest])
	if worst_joint > MAX_JOINT_ERROR:
		_problems.append("%s: an axle left its suspension by %.1f px" % [id, worst_joint])
	session.free()


func _joint_error(bike: Motorcycle) -> float:
	var worst: float = 0.0
	for part: Array in [["RearSuspension", bike.rear_wheel], ["FrontSuspension", bike.front_wheel]]:
		var joint: GrooveJoint2D = bike.chassis.get_node(part[0] as String)
		var local: Vector2 = (joint.global_transform.affine_inverse()
				* (part[1] as BikeWheel).global_position)
		worst = maxf(worst, local.distance_to(Vector2(0.0, clampf(local.y, 0.0, joint.length))))
	return worst


func _check_memory() -> void:
	var path: String = "user://soak_progress_%d.cfg" % OS.get_process_id()
	var app: App = load("res://scenes/app.tscn").instantiate()
	app.starts_at_title = false
	app.unlocks_all = false
	app.progress_path = path
	app.settings_path = "user://soak_%d.cfg" % OS.get_process_id()
	app.ghost_folder = "user://soak_ghosts"
	root.add_child(app)
	var first: Dictionary = {}
	var last: Dictionary = {}
	for round_number: int in ROUNDS:
		for i: int in app.catalog.levels.size():
			app.ride(i)
			await _frames(4)
			for attempt: int in 5:
				app.session.bike.crash()
				await _frames(4)
				app.session.retry()
				await _frames(2)
			app.session.pause()
			await _frames(2)
			app.show_levels()
			await _frames(2)
		last = {
			"objects": Performance.get_monitor(Performance.OBJECT_COUNT),
			"nodes": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
			"resources": Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),
			"orphans": Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
			"KB": floorf(Performance.get_monitor(Performance.MEMORY_STATIC) / 1024.0)}
		print("INFO round %d: %s" % [round_number + 1, last])
		# The first round fills caches, so the second is the baseline.
		if round_number == 1:
			first = last
	for key: String in ["objects", "nodes", "resources", "orphans"]:
		# Objects vary by about a dozen between rounds, without a trend over 14 rounds.
		if last[key] > first[key] + (16.0 if key == "objects" else 2.0):
			_problems.append("%s grew from %d to %d" % [key, first[key], last[key]])
	if last["KB"] > first["KB"] * 1.03:
		_problems.append("memory grew from %d to %d KB" % [first["KB"], last["KB"]])
	app.free()
	DirAccess.remove_absolute(path)


func _frames(count: int) -> void:
	for i: int in count:
		await process_frame


## Mostly follows the autopilot, so it sees the whole level, with bursts of
## random input in between.
class WildRider:
	extends Autopilot
	var _random := RandomNumberGenerator.new()
	var _left: int = 0
	var _is_wild: bool = false
	var _throttle: float = 0.0
	var _brake: float = 0.0
	var _lean: float = 0.0

	func _init(session: GameSession, seed_value: int) -> void:
		super(session)
		_random.seed = seed_value

	func advance() -> void:
		_left -= 1
		if _left > 0:
			return
		_left = _random.randi_range(10, 200)
		_is_wild = _random.randf() < 0.45
		target_speed = _random.randf_range(350.0, 1000.0)
		_throttle = float(_random.randf() < 0.7)
		_brake = float(_random.randf() < 0.25)
		_lean = float(_random.randi_range(-1, 1))

	func throttle() -> float:
		return _throttle if _is_wild else super()

	func brake() -> float:
		return _brake if _is_wild else super()

	func lean() -> float:
		return _lean if _is_wild else super()
