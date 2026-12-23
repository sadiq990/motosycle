extends SceneTree
## Rides the main scene with the autopilot in a real window and saves
## screenshots, then crashes the bike to show the crash prompt.
##
##   godot --path GameProject --script res://tests/capture.gd -- <output folder>

const SHOTS: Array[float] = [0.6, 4.4, 6.75, 11.0]


func _initialize() -> void:
	await process_frame
	var folder: String = OS.get_cmdline_user_args()[0]
	var session: GameSession = load("res://scenes/main.tscn").instantiate()
	root.add_child(session)
	session.set_physics_process(false)
	var autopilot := Autopilot.new(session.terrain.surface)
	var next: int = 0
	var ticks: int = 0
	var frames: PackedFloat64Array = []
	process_frame.connect(func() -> void: frames.append(root.get_process_delta_time() * 1000.0))
	while next < SHOTS.size():
		autopilot.steer(session.bike)
		await physics_frame
		ticks += 1
		if ticks >= SHOTS[next] * 240.0:
			await _save(folder.path_join("shot_%d.png" % next))
			next += 1
	session.bike.crash()
	for i: int in 20:
		await process_frame
	await _save(folder.path_join("shot_crash.png"))
	frames.sort()
	print("INFO renderer=%s frames=%d median=%.1f ms p95=%.1f ms physics=%.2f ms" % [
			RenderingServer.get_current_rendering_method(), frames.size(),
			frames[floori(frames.size() * 0.5)], frames[floori(frames.size() * 0.95)],
			Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS) * 1000.0])
	quit()


func _save(path: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
