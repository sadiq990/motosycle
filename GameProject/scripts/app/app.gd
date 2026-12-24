class_name App
extends Node
## Moves between the level list and a ride, and records results.

const RIDE_SCENE: PackedScene = preload("res://scenes/main.tscn")
const GARAGE_SCENE: PackedScene = preload("res://scenes/ui/garage.tscn")
const LEVELS_SCENE: PackedScene = preload("res://scenes/ui/level_select.tscn")

## Stands in for a level number during a Last Light ride.
const LAST_LIGHT: int = -1
const LONG_ROAD: int = -2

@export var catalog: LevelCatalog
@export var garage: GarageCatalog

## Replaceable before adding to the tree, so tests never touch real results.
var progress_path: String = "user://progress.cfg"
var settings_path: String = "user://settings.cfg"
var ghost_folder: String = "user://ghosts"
var progress: PlayerProgress
var session: GameSession
var level_select: LevelSelect
var garage_screen: GarageScreen

## The level being ridden, LAST_LIGHT, or LONG_ROAD.
var _index: int = 0
var _road: int = 1
## The day of the Last Light track being ridden, even past midnight.
var _day: String = ""


func _ready() -> void:
	progress = PlayerProgress.new(progress_path)
	for level: LevelData in catalog.levels:
		progress.follow_revision(level)
	GameSettings.new(settings_path).apply_sound()
	($Music as AudioStreamPlayer).play()
	show_levels()


func show_levels() -> void:
	_clear()
	level_select = LEVELS_SCENE.instantiate()
	level_select.level_chosen.connect(ride)
	level_select.last_light_chosen.connect(ride_last_light)
	level_select.road_chosen.connect(func() -> void: ride_road(progress.next_road()))
	level_select.garage_chosen.connect(show_garage)
	add_child(level_select)
	# "--unlock" opens every level for playtests, without changing the results.
	level_select.setup(catalog, progress, _is_unlocked_for_playtest())


func show_garage() -> void:
	_clear()
	garage_screen = GARAGE_SCENE.instantiate()
	garage_screen.setup(garage, progress, 99 if _is_unlocked_for_playtest()
			else catalog.medal_points(progress))
	garage_screen.closed.connect(show_levels)
	add_child(garage_screen)


func _is_unlocked_for_playtest() -> bool:
	return "--unlock" in OS.get_cmdline_user_args()


func ride(index: int) -> void:
	_clear()
	_index = index
	session = RIDE_SCENE.instantiate()
	session.level = catalog.levels[index]
	_connect_level()


## One of the long roads, which run through the night. There is always a next one.
func ride_road(number: int) -> void:
	_clear()
	_index = LONG_ROAD
	_road = number
	session = RIDE_SCENE.instantiate()
	session.level = DailyCourse.build_road(number)
	session.is_journey = true
	_connect_level()


func _connect_level() -> void:
	session.rival = GhostTrack.load_from(_ghost_path())
	session.finished.connect(_on_finished)
	session.crashed.connect(_on_crashed)
	session.next_requested.connect(_ride_next)
	session.skip_requested.connect(_on_skip_requested)
	_start_session()


## One long track for everyone, new every day.
func ride_last_light() -> void:
	_clear()
	_index = LAST_LIGHT
	_day = DailyCourse.today()
	session = RIDE_SCENE.instantiate()
	session.level = DailyCourse.build(_day)
	session.daylight = Daylight.new()
	# A ghost from another day would ride a track that is gone.
	if progress.best_run(_day) > 0:
		session.rival = GhostTrack.load_from(_ghost_path())
	session.run_ended.connect(_on_run_ended)
	_start_session()


func _start_session() -> void:
	session.settings_path = settings_path
	session.model = garage.model_for(progress)
	session.paint = garage.paint_for(progress)
	session.levels_requested.connect(show_levels)
	add_child(session)


func _clear() -> void:
	for screen: Node in [session, level_select, garage_screen]:
		if is_instance_valid(screen):
			# Out of the tree now, so two rides never share the physics world.
			remove_child(screen)
			screen.queue_free()
	session = null
	level_select = null
	garage_screen = null


func _ride_next() -> void:
	if _index == LONG_ROAD:
		ride_road(_road + 1)
	else:
		ride(_index + 1)


func _on_finished(seconds: float, is_clean: bool) -> void:
	var id: StringName = session.level.id
	var points: int = catalog.medal_points(progress)
	var is_best: bool = progress.record_finish(id, seconds, is_clean)
	session.hud.offer_levels(_has_next(), is_best)
	session.hud.show_style_result(session.tricks.score, progress.best_style(id),
			progress.record_style(id, session.tricks.score))
	session.hud.show_opened(garage.opened_between(points, catalog.medal_points(progress)))
	_keep_ghost()


func _on_run_ended(metres: int) -> void:
	var is_farthest: bool = metres > progress.best_run()
	if progress.record_run(_day, metres) and session.recording.is_complete():
		session.recording.save(_ghost_path())
		session.adopt_rival(session.recording)
	var style: int = session.tricks.score
	session.hud.show_style_result(style, progress.best_style(DailyCourse.ID),
			progress.record_style(DailyCourse.ID, style))
	session.hud.show_run_result(progress.best_run(_day), progress.best_run(), is_farthest)


## The fastest recorded ride becomes the ghost, also right away for "Ride again".
func _keep_ghost() -> void:
	var ride_track: GhostTrack = session.recording
	if not ride_track.is_complete():
		return
	if session.rival == null or ride_track.finish_time < session.rival.finish_time:
		ride_track.save(_ghost_path())
		session.adopt_rival(ride_track)


func _ghost_path() -> String:
	# A ghost from an earlier shape would ride through the ground.
	var level: LevelData = session.level
	var shape: String = "" if level.revision == 1 else "_%d" % level.revision
	return ghost_folder.path_join("%s%s.ghost" % [level.id, shape])


func _on_crashed() -> void:
	var id: StringName = session.level.id
	progress.record_crash(id)
	if progress.can_skip(id) and _has_next():
		session.hud.offer_skip()


func _on_skip_requested() -> void:
	progress.skip(session.level.id)
	_ride_next()


func _has_next() -> bool:
	return _index == LONG_ROAD or _index + 1 < catalog.levels.size()
