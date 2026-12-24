extends SceneTree
## Rides the track of a rival with a test rider and saves the ride that the
## player meets. Run it again after changing the track generator or the bikes.
##
##   godot --headless --fixed-fps 60 --path GameProject \
##       --script res://tests/record_rivals.gd -- <rival> <speed> [save]
##
## The rider keeps the given speed, and the speed on the board where one stands.

const TICKS: int = 240
## A rider on a road picks up speed this long before a board and keeps it after.
const BEFORE_BOARD: float = 900.0
const AFTER_BOARD: float = 1900.0
const MARGIN: float = 90.0
## Tried in this order when the ride ends in a crash.
const OFFSETS: Array[float] = [0.0, 70.0, -60.0, 140.0, -120.0, 35.0, -30.0, 210.0, 105.0, 280.0]
## The rival comes from a little behind, so both bikes can be seen at the start.
const BEHIND: float = 190.0
const ROLL_OUT: float = 3.0


func _initialize() -> void:
	await process_frame
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	var list: RivalList = load("res://resources/rivals.tres")
	for rival: Rival in list.rivals:
		if rival.id == StringName(arguments[0]):
			await _record(rival, float(arguments[1]), arguments.size() > 2)
	quit()


func _record(rival: Rival, speed: float, should_save: bool) -> void:
	var garage: GarageCatalog = load("res://resources/bike/garage.tres")
	var session: GameSession = load("res://scenes/main.tscn").instantiate()
	session.level = DailyCourse.build_duel(rival)
	session.settings_path = "user://record_%s_%d.cfg" % [rival.id, OS.get_process_id()]
	for model: BikeModel in garage.models:
		if model.id == rival.bike:
			session.model = model
	session.paint = rival.paint
	root.add_child(session)
	# Speeds are chosen gate by gate: only the stretch with the crash changes.
	var stops: PackedFloat32Array = [-INF]
	stops.append_array(session.level.checkpoints)
	var choice: PackedInt32Array = []
	choice.resize(stops.size())
	for attempt: int in 60:
		var reached: float = await _ride(session, _plan(session.level, stops, choice, speed))
		if session.is_finished:
			break
		var stretch: int = 0
		while stretch + 1 < stops.size() and stops[stretch + 1] < reached:
			stretch += 1
		# A crash right behind a gate comes from the speed before it.
		while stretch > 0 and choice[stretch] >= OFFSETS.size() - 1:
			choice[stretch] = 0
			stretch -= 1
		if choice[stretch] >= OFFSETS.size() - 1:
			break
		print("RETRY %s: crash at %.0f after gate %d, %d s" % [rival.id, reached, stretch,
				roundi(Time.get_ticks_msec() / 1000.0)])
		choice[stretch] += 1
	var distance: float = session.level.finish_x - session.level.start_x
	if session.is_finished:
		var ride: GhostTrack = session.recording
		var finish_time: float = ride.finish_time
		for i: int in roundi(ROLL_OUT * TICKS):
			await physics_frame
			ride.record(finish_time + float(i) / TICKS, session.bike)
		print("RIVAL %s speed %d: %.2f s, %.0f px/s, %d gates, choices %s" % [rival.id, speed,
				finish_time, distance / finish_time, session.level.checkpoints.size(), choice])
		if should_save:
			ride.save(rival.ride_path())
	else:
		print("FAIL %s speed %d: no way to the finish, choices %s" % [rival.id, speed, choice])
	DirAccess.remove_absolute(session.settings_path)
	session.free()


## Returns how far the bike came.
func _ride(session: GameSession, plan: PackedVector2Array) -> float:
	# Nobody rides until the bike is in its place.
	session.rider = PlayerInput.new()
	session.restart()
	var start: float = session.level.start_x - BEHIND
	for body: RigidBody2D in [session.bike.chassis, session.bike.rear_wheel, session.bike.front_wheel]:
		PhysicsServer2D.body_set_state(body.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM,
				body.global_transform.translated(Vector2(start - session.level.start_x, 0.0)))
	# The clock and the recording start with the first control, from the new place.
	for i: int in 24:
		await physics_frame
	var pilot := Autopilot.new(session)
	pilot.plan = plan
	session.rider = pilot
	var farthest: float = 0.0
	var stalled: int = 0
	for i: int in 150 * TICKS:
		await physics_frame
		var x: float = session.bike.chassis.global_position.x
		stalled = 0 if x > farthest + 0.1 else stalled + 1
		farthest = maxf(farthest, x)
		if session.is_finished or session.bike.is_crashed or stalled > 4 * TICKS:
			break
	return farthest


func _plan(level: LevelData, stops: PackedFloat32Array, choice: PackedInt32Array,
		speed: float) -> PackedVector2Array:
	var plan: PackedVector2Array = []
	for i: int in stops.size():
		plan.append(Vector2(stops[i], speed + OFFSETS[choice[i]]))
		var end: float = stops[i + 1] if i + 1 < stops.size() else level.finish_x
		for board: Vector2 in level.signs:
			if board.x >= stops[i] and board.x < end:
				var needed: float = maxf(board.y + MARGIN, speed) + OFFSETS[choice[i]]
				plan.append(Vector2(board.x - BEFORE_BOARD, needed))
				plan.append(Vector2(board.x + AFTER_BOARD, speed + OFFSETS[choice[i]]))
	# Boards may reach back over a gate, and each step holds until the next.
	var steps: Array = Array(plan)
	steps.sort_custom(func(a: Vector2, b: Vector2) -> bool: return a.x < b.x)
	return PackedVector2Array(steps)
