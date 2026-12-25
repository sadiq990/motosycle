extends SceneTree
## Saves screenshots of the level list, the result panels, and two places in
## every level, in a real window.
##
##   godot --path GameProject --script res://tests/capture_levels.gd -- <output folder> [phone]

const PROGRESS: String = "user://capture_progress.cfg"
const SETTINGS: String = "user://capture_settings.cfg"
## Two distances worth looking at in each level, in catalog order.
const PLACES: Array[Vector2] = [
	Vector2(3100, 7700), Vector2(3000, 7000), Vector2(3700, 9300), Vector2(5500, 11300),
	Vector2(4500, 9500), Vector2(4100, 7600), Vector2(2650, 6450), Vector2(3050, 6500),
	Vector2(3600, 7600), Vector2(6400, 8800),
	Vector2(8600, 16700), Vector2(4000, 16300), Vector2(11300, 20400), Vector2(3700, 22700),
	Vector2(7700, 18000),
	Vector2(1950, 8600), Vector2(3800, 13000), Vector2(3300, 9150), Vector2(4400, 12000),
	Vector2(8900, 18500)]

var _folder: String


func _initialize() -> void:
	await process_frame
	root.unfocusable = true
	root.mouse_passthrough = true
	_folder = OS.get_cmdline_user_args()[0]
	DirAccess.remove_absolute(PROGRESS)
	var app: App = load("res://scenes/app.tscn").instantiate()
	app.starts_at_title = false
	app.unlocks_all = false
	app.progress_path = PROGRESS
	app.settings_path = SETTINGS
	app.ghost_folder = "user://capture_ghosts"
	root.add_child(app)
	if "phone" in OS.get_cmdline_user_args():
		root.size = Vector2i(1560, 720)
	await _show(app, "menu_new")
	(app.find_child("OpenCredits", true, false) as Button).pressed.emit()
	await _show(app, "credits")
	for i: int in app.catalog.levels.size():
		app.ride(i)
		for place: float in [PLACES[i].x, PLACES[i].y]:
			app.session.level.checkpoints[0] = place
			app.session.course.update_progress(place)
			app.session.retry()
			await _show(app, "level_%02d_%d" % [i + 1, int(place)])
	app.progress.record_finish(&"first_light", app.catalog.levels[0].gold_time, true)
	app.progress.record_finish(&"long_shadow", app.catalog.levels[1].silver_time, true)
	app.progress.record_finish(&"open_air", app.catalog.levels[2].bronze_time, false)
	app.progress.record_finish(&"loose_stone", 99.0, false)
	app.show_levels()
	await _show(app, "menu_progress")
	app.ride(4)
	app.session.elapsed = app.catalog.levels[4].silver_time
	app.session.course.update_progress(app.session.level.finish_x)
	await _show(app, "finish")
	app.ride(5)
	for i: int in PlayerProgress.SKIP_AFTER:
		app.session.course.update_progress(app.session.level.checkpoints[0])
		app.session.bike.crash()
		if i < PlayerProgress.SKIP_AFTER - 1:
			app.session.retry()
	await _show(app, "crash_skip")
	app.session.retry()
	app.session.pause()
	await _show(app, "pause")
	app.session.resume()
	for path: String in [PROGRESS, SETTINGS]:
		DirAccess.remove_absolute(path)
	quit()


func _show(app: App, title: String) -> void:
	if "phone" in OS.get_cmdline_user_args():
		for area: Node in app.find_children("SafeArea", "", true, false):
			(area as SafeArea).apply(Vector4(108, 0, 108, 39))
		if app.session:
			app.session.hud.use_touch()
	for i: int in 24:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(_folder.path_join(title + ".png"))
