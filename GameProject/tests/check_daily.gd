extends SceneTree
## Proves that Last Light tracks can be ridden: a simple rider must get from
## every gate to the next at one of several speeds.
##
##   godot --headless --fixed-fps 60 --path GameProject \
##       --script res://tests/check_daily.gd -- <first day of January 2027> <days> [length]

const TICKS: int = 240
const SPEEDS: Array[float] = [720.0, 620.0, 820.0, 520.0, 920.0, 420.0]
const PATIENCE: int = 14 * TICKS


func _initialize() -> void:
	await process_frame
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	var length: float = float(arguments[2]) if arguments.size() > 2 else INF
	var failures: int = 0
	for i: int in int(arguments[1]):
		var day: String = "2027-01-%02d" % (int(arguments[0]) + i)
		failures += await _check_day(day, length)
	for i: int in 10:
		await process_frame
	quit(1 if failures else 0)


func _check_day(day: String, length: float) -> int:
	var session: GameSession = load("res://scenes/main.tscn").instantiate()
	session.level = DailyCourse.build(day)
	session.settings_path = "user://check_daily_%d.cfg" % OS.get_process_id()
	root.add_child(session)
	var stops: PackedFloat32Array = [session.level.start_x]
	stops.append_array(session.level.checkpoints)
	stops.append(session.level.finish_x)
	var stuck: int = 0
	var tries: PackedInt32Array = [0, 0, 0, 0, 0, 0]
	for i: int in stops.size() - 1:
		if stops[i] > length:
			break
		var passed: bool = false
		for attempt: int in SPEEDS.size():
			if await _rides(session, stops[i], stops[i + 1], SPEEDS[attempt]):
				passed = true
				tries[attempt] += 1
				break
		if not passed:
			stuck += 1
			print("FAIL %s: no way from %.0f to %.0f" % [day, stops[i], stops[i + 1]])
	print("DAY %s: %d gates, passed at each try %s, stuck %d" % [
			day, stops.size() - 2, tries, stuck])
	session.free()
	return stuck


func _rides(session: GameSession, from: float, to: float, speed: float) -> bool:
	session.restart()
	session.bike.position = Vector2(from, session.terrain.height_at(from) - GameSession.SPAWN_CLEARANCE)
	var pilot := Autopilot.new(session)
	pilot.target_speed = speed
	pilot.max_speed = speed + 100.0
	session.rider = pilot
	for i: int in PATIENCE:
		await physics_frame
		if session.bike.is_crashed:
			return false
		if session.bike.rear_wheel.global_position.x > to:
			return true
	return false
