extends SceneTree
## Measures the cost of each level in a real window, without waiting for the
## display. Run it alone, because anything else running changes the result.
##
##   godot --path GameProject --script res://tests/performance.gd

const SECONDS: float = 4.0


func _initialize() -> void:
	await process_frame
	root.unfocusable = true
	root.mouse_passthrough = true
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	var catalog: LevelCatalog = load("res://levels/catalog.tres")
	print("level          open ms  frame ms  p99 ms  physics ms  gpu ms  draws  primitives")
	var levels: Array[LevelData] = catalog.levels.duplicate()
	levels.append(DailyCourse.build("2027-05-01"))
	levels.append(DailyCourse.build_road(9))
	var rival: Rival = (load("res://resources/rivals.tres") as RivalList).rivals[4]
	levels.append(DailyCourse.build_duel(rival))
	var park: StuntPark = (load("res://resources/stunts.tres") as StuntList).parks[5]
	levels.append(StuntCourse.build_park(park))
	for level: LevelData in levels:
		var session: GameSession = load("res://scenes/main.tscn").instantiate()
		session.level = level
		if level.id == DailyCourse.ID:
			session.daylight = Daylight.new()
		if level.id == park.id:
			session.park = park
		session.is_journey = level.id == DailyCourse.road_id(9)
		if level.id == rival.level_id():
			session.opponent = rival
			session.opponent_ride = rival.load_ride()
			session.opponent_model = BikeModel.new()
		session.settings_path = "user://performance.cfg"
		var before: int = Time.get_ticks_usec()
		root.add_child(session)
		var opened: float = (Time.get_ticks_usec() - before) / 1000.0
		session.hud.use_touch()
		if session.is_journey:
			# The middle of the night costs the most to draw.
			session.course.update_progress(level.checkpoints[level.checkpoints.size() / 2])
			session.retry()
		session.rider = Autopilot.new(session)
		for i: int in 30:
			await process_frame
		var frames: PackedFloat64Array = []
		var physics: float = 0.0
		var gpu: float = 0.0
		var draws: int = 0
		var primitives: int = 0
		var start: int = Time.get_ticks_usec()
		var previous: int = start
		while previous - start < SECONDS * 1000000.0:
			await process_frame
			var now: int = Time.get_ticks_usec()
			frames.append((now - previous) / 1000.0)
			previous = now
			physics += Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS)
			gpu += RenderingServer.viewport_get_measured_render_time_gpu(root.get_viewport_rid())
			draws = maxi(draws, int(Performance.get_monitor(
					Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
			primitives = maxi(primitives, int(Performance.get_monitor(
					Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
			if session.bike.is_crashed:
				session.restart()
		frames.sort()
		print("%-14s %7.1f %9.2f %7.2f %11.2f %7.2f %6d %11d" % [level.id, opened,
				frames[floori(frames.size() * 0.5)], frames[floori(frames.size() * 0.99)],
				physics / frames.size() * 1000.0, gpu / frames.size(), draws, primitives])
		session.free()
		await process_frame
	quit()
