extends SceneTree
## Shows how far a careful, crash-free rider gets in Last Light, to balance the
## light against the track.
##
##   godot --headless --fixed-fps 60 --path GameProject --script res://tests/daily_balance.gd -- <speed>

const TICKS: int = 240


func _initialize() -> void:
	await process_frame
	var speed: float = float(OS.get_cmdline_user_args()[0])
	for i: int in 4:
		var session: GameSession = load("res://scenes/main.tscn").instantiate()
		session.level = DailyCourse.build("2027-04-%02d" % (i + 1))
		session.daylight = Daylight.new()
		session.settings_path = "user://balance_%d.cfg" % OS.get_process_id()
		root.add_child(session)
		var pilot := Autopilot.new(session)
		pilot.target_speed = speed
		pilot.max_speed = speed + 100.0
		session.rider = pilot
		var ticks: int = 0
		while not session.is_finished and ticks < 150 * TICKS:
			await physics_frame
			ticks += 1
		print("RUN speed %.0f day %d: %d m in %.0f s, crashed=%s" % [speed, i + 1,
				session.metres(), session.elapsed, session.bike.is_crashed])
		session.free()
	for i: int in 10:
		await process_frame
	quit()
