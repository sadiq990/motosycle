extends SceneTree
## Rides the main scene with the autopilot in a real window. Saves screenshots
## at chosen distances, plus a crash, a checkpoint retry, and the finish.
##
##   godot --path GameProject --script res://tests/capture.gd -- <output folder>

const SHOTS: Array[float] = [700.0, 1960.0, 2230.0, 3300.0, 4480.0, 5580.0, 6500.0, 7560.0]
const CRASH_AFTER: float = 4480.0
const TIME_LIMIT_TICKS: int = 40 * 240

var _folder: String


func _initialize() -> void:
	await process_frame
	# Someone may be typing or clicking while this window is open.
	root.unfocusable = true
	root.mouse_passthrough = true
	_folder = OS.get_cmdline_user_args()[0]
	var session: GameSession = load("res://scenes/main.tscn").instantiate()
	root.add_child(session)
	session.rider = Autopilot.new(session)
	var frames: PackedFloat64Array = []
	process_frame.connect(func() -> void: frames.append(root.get_process_delta_time() * 1000.0))
	var next: int = 0
	var ticks: int = 0
	while not session.is_finished and ticks < TIME_LIMIT_TICKS:
		await physics_frame
		ticks += 1
		if next < SHOTS.size() and session.bike.chassis.global_position.x >= SHOTS[next]:
			await _save("ride_%d" % int(SHOTS[next]))
			if SHOTS[next] == CRASH_AFTER:
				session.bike.crash()
				for i: int in 3:
					await _frames(14)
					await _save("crash_%d" % i)
				session.retry()
			next += 1
	await _frames(40)
	await _save("finish")
	frames.sort()
	print("INFO finished=%s time=%.2f renderer=%s frames=%d median=%.1f ms p95=%.1f ms" % [
			session.is_finished, session.elapsed, RenderingServer.get_current_rendering_method(),
			frames.size(), frames[floori(frames.size() * 0.5)], frames[floori(frames.size() * 0.95)]])
	quit()


func _frames(count: int) -> void:
	for i: int in count:
		await process_frame


func _save(title: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(_folder.path_join(title + ".png"))
