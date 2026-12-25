class_name App
extends Node
## Moves between the title, the level list, and a ride, and records results.

const RIDE_SCENE: PackedScene = preload("res://scenes/main.tscn")
const GARAGE_SCENE: PackedScene = preload("res://scenes/ui/garage.tscn")
const TITLE_SCENE: PackedScene = preload("res://scenes/ui/title_screen.tscn")
const CHAPTER_SCENE: PackedScene = preload("res://scenes/ui/chapter_opening.tscn")
const LEVELS_SCENE: PackedScene = preload("res://scenes/ui/level_select.tscn")

## Stands in for a level number during a Last Light ride.
const LAST_LIGHT: int = -1
const LONG_ROAD: int = -2
const DUEL: int = -3
const STUNT: int = -4

@export var catalog: LevelCatalog
@export var garage: GarageCatalog
@export var goals: GoalList
@export var rivals: RivalList
@export var stunts: StuntList

## Replaceable before adding to the tree, so tests never touch real results.
var progress_path: String = "user://progress.cfg"
var settings_path: String = "user://settings.cfg"
var ghost_folder: String = "user://ghosts"
## Tests turn this off, to start in the level list.
var starts_at_title: bool = true
## Opens every level, rival, park, and the whole garage, without changing the
## results. For playtests, so only a debug build does it: a release for a store
## is always locked. "--locked" shows a debug build the way players will see it.
var unlocks_all: bool = OS.is_debug_build() and not "--locked" in OS.get_cmdline_user_args()
var progress: PlayerProgress
var session: GameSession
var level_select: LevelSelect
var garage_screen: GarageScreen
var chapter_opening: ChapterOpening
var title_screen: TitleScreen

## The level being ridden, LAST_LIGHT, LONG_ROAD, DUEL, or
## STUNT.
var _index: int = 0
var _road: int = 1
## The place of the rival in the list.
var _duel: int = 0
var _park: int = 0
## The last level ridden from the list, DUEL or STUNT after one of those,
## or -1.
var _last_level: int = -1
## The first level of a chapter that this ride opened, or -1.
var _new_chapter: int = -1
var _chapters_before: Array[bool] = []
## Points before the last result, to name what new ones opened.
var _points_shown: int = 0
## The day of the Last Light track being ridden, even past midnight.
var _day: String = ""


func _ready() -> void:
	progress = PlayerProgress.new(progress_path)
	for level: LevelData in catalog.levels:
		progress.follow_revision(level)
	GameSettings.new(settings_path).apply_sound()
	($Music as AudioStreamPlayer).play()
	if starts_at_title:
		show_title()
	else:
		show_levels()


func show_title() -> void:
	_clear()
	var next: int = catalog.next_to_ride(progress)
	title_screen = TITLE_SCENE.instantiate()
	title_screen.wear(garage.model_for(progress), garage.paint_for(progress),
			garage.gear_for(progress))
	title_screen.setup("%d  %s" % [next + 1, catalog.levels[next].title] if next >= 0
			else "Long Road %d" % progress.next_road(),
			"%d of %d levels finished" % [catalog.finished_count(progress), catalog.levels.size()]
			if catalog.passed_count(progress) > 0 else "Ride. Flip. Hold on.",
			GameSettings.new(settings_path))
	title_screen.play_chosen.connect(func() -> void:
		if next >= 0:
			ride(next)
		else:
			ride_road(progress.next_road()))
	title_screen.levels_chosen.connect(show_levels)
	title_screen.last_light_chosen.connect(ride_last_light)
	title_screen.duels_chosen.connect(_show_page.bind(LevelSelect.Page.DUELS))
	title_screen.stunts_chosen.connect(_show_page.bind(LevelSelect.Page.STUNTS))
	title_screen.garage_chosen.connect(show_garage.bind(show_title))
	add_child(title_screen)


func _show_page(page: LevelSelect.Page) -> void:
	show_levels()
	level_select.show_page(page)


func show_levels() -> void:
	_clear()
	level_select = LEVELS_SCENE.instantiate()
	level_select.level_chosen.connect(ride)
	level_select.last_light_chosen.connect(ride_last_light)
	level_select.road_chosen.connect(func() -> void: ride_road(progress.next_road()))
	level_select.duel_chosen.connect(ride_duel)
	level_select.stunt_chosen.connect(ride_stunt)
	level_select.garage_chosen.connect(show_garage.bind(show_levels))
	level_select.title_chosen.connect(show_title)
	add_child(level_select)
	level_select.setup(catalog, progress, goals, unlocks_all, _last_level)
	level_select.setup_duels(rivals, progress, unlocks_all, _last_level == DUEL)
	level_select.setup_stunts(stunts, progress, unlocks_all, _last_level == STUNT)


## Introduces a chapter, and then goes on with `later`, unless the player wants
## to ride it at once.
func show_chapter(index: int, later: Callable) -> void:
	_new_chapter = -1
	_clear()
	chapter_opening = CHAPTER_SCENE.instantiate()
	chapter_opening.setup(index == catalog.winter_chapter, catalog.levels[index].title)
	chapter_opening.wear(garage.model_for(progress), garage.paint_for(progress),
			garage.gear_for(progress))
	chapter_opening.ride_chosen.connect(ride.bind(index))
	chapter_opening.later_chosen.connect(later)
	add_child(chapter_opening)


## Leaves a ride. A chapter that it opened comes first.
func _leave(later: Callable) -> void:
	if _new_chapter >= 0:
		show_chapter(_new_chapter, later)
	else:
		later.call()


func _open_chapters() -> Array[bool]:
	var open: Array[bool] = []
	for index: int in catalog.chapters():
		open.append(catalog.is_unlocked(index, progress))
	return open


func _look_for_new_chapter() -> void:
	var now: Array[bool] = _open_chapters()
	for i: int in now.size():
		if now[i] and not _chapters_before[i]:
			_new_chapter = catalog.chapters()[i]
	_chapters_before = now


## `back` is where the garage was opened from.
func show_garage(back: Callable = show_levels) -> void:
	_clear()
	garage_screen = GARAGE_SCENE.instantiate()
	garage_screen.setup(garage, progress, 99 if unlocks_all
			else points())
	garage_screen.closed.connect(back)
	add_child(garage_screen)


func ride(index: int) -> void:
	_clear()
	_index = index
	_last_level = index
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


## A race against one rival, who starts with the player.
func ride_duel(index: int) -> void:
	_clear()
	_index = DUEL
	_duel = index
	_last_level = DUEL
	var rival: Rival = rivals.rivals[index]
	session = RIDE_SCENE.instantiate()
	session.level = DailyCourse.build_duel(rival)
	session.opponent = rival
	session.opponent_ride = rival.load_ride()
	session.opponent_model = garage.model_named(rival.bike)
	session.duel_ended.connect(_on_duel_ended)
	session.next_requested.connect(_leave.bind(_ride_next))
	_start_session()


## A park that is ridden for points.
func ride_stunt(index: int) -> void:
	_clear()
	_index = STUNT
	_park = index
	_last_level = STUNT
	session = RIDE_SCENE.instantiate()
	session.park = stunts.parks[index]
	session.level = StuntCourse.build_park(session.park)
	session.best_points = progress.best_style(session.park.id)
	session.stunt_ended.connect(_on_stunt_ended)
	session.next_requested.connect(_leave.bind(_ride_next))
	_start_session()


func _connect_level() -> void:
	session.teaches = not progress.is_finished(session.level.id) and (_index >= 0 or _road == 1)
	session.rival = GhostTrack.load_from(_ghost_path())
	session.finished.connect(_on_finished)
	session.crashed.connect(_on_crashed)
	session.next_requested.connect(_leave.bind(_ride_next))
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
	session.gear = garage.gear_for(progress)
	session.levels_requested.connect(_leave.bind(show_levels))
	session.title_requested.connect(_leave.bind(show_title))
	_new_chapter = -1
	_chapters_before = _open_chapters()
	add_child(session)
	session.tricks.trick_landed.connect(_on_trick_landed)
	_points_shown = points()


func _clear() -> void:
	for screen: Node in [session, level_select, garage_screen, chapter_opening, title_screen]:
		if is_instance_valid(screen):
			# Out of the tree now, so two rides never share the physics world.
			remove_child(screen)
			screen.queue_free()
	session = null
	level_select = null
	garage_screen = null
	chapter_opening = null
	title_screen = null


func _ride_next() -> void:
	if _index == LONG_ROAD:
		ride_road(_road + 1)
	elif _index == DUEL:
		ride_duel(_duel + 1)
	elif _index == STUNT:
		ride_stunt(_park + 1)
	else:
		ride(_index + 1)


func _on_finished(seconds: float, is_clean: bool) -> void:
	var id: StringName = session.level.id
	var before: Array[Goal] = goals.reached(progress, catalog)
	var had_rival: bool = rivals.is_open(0, progress, catalog.passed_count(progress))
	var is_best: bool = progress.record_finish(id, seconds, is_clean)
	session.hud.offer_levels(_has_next(), is_best)
	session.hud.show_style_result(session.tricks.score, progress.best_style(id),
			progress.record_style(id, session.tricks.score))
	if _index == LONG_ROAD:
		progress.record_feat("roads", _road)
		if is_clean:
			progress.record_feat("clean_roads", 1)
	_show_rewards(before)
	_look_for_new_chapter()
	if not had_rival and rivals.is_open(0, progress, catalog.passed_count(progress)):
		session.hud.add_detail("New: stunt parks, and a duel with %s." % rivals.rivals[0].title)
	_keep_ghost()


func _on_duel_ended(margin: float) -> void:
	var id: StringName = session.level.id
	var before: Array[Goal] = goals.reached(progress, catalog)
	var is_first_win: bool = margin > 0.0 and not progress.has_won(id)
	progress.record_duel(id, margin > 0.0)
	progress.record_finish(id, session.elapsed, session.is_clean)
	# What the points open says more than the points.
	if is_first_win and garage.opened_between(_points_shown, points()).is_empty():
		session.hud.add_detail("%d points for the garage" % rivals.reward)
	if rivals.is_open(_duel + 1, progress, catalog.passed_count(progress)):
		# After a win the way on comes first, after a loss another try does.
		if margin > 0.0:
			session.hud.offer_next_rival(rivals.rivals[_duel + 1].title)
	_show_rewards(before)


func _on_stunt_ended(points_made: int, is_complete: bool) -> void:
	var id: StringName = session.park.id
	var before: Array[Goal] = goals.reached(progress, catalog)
	if is_complete:
		progress.record_finish(id, session.elapsed, session.is_clean)
		progress.record_style(id, points_made)
		session.best_points = progress.best_style(id)
	else:
		progress.record_loss(id)
	if stunts.is_open(_park + 1, progress, catalog.passed_count(progress)):
		session.hud.offer_next_park()
	_show_rewards(before)


## Points from medals, goals, beaten rivals, and stunt parks.
func points() -> int:
	return (catalog.medal_points(progress) + goals.reached(progress, catalog).size()
			+ rivals.points(progress) + stunts.points(progress))


## Tricks count at once, so a goal is announced in the ride that reached it.
func _on_trick_landed(_title: String, _points: int) -> void:
	var before: Array[Goal] = goals.reached(progress, catalog)
	progress.record_feat("flips", session.tricks.best_flips)
	progress.record_feat("chain", session.tricks.best_chain)
	progress.record_feat("wheelie", floori(session.tricks.best_wheelie))
	if _index != STUNT:
		# A park is built for points, so it would give this goal away.
		progress.record_feat("style", session.tricks.score)
	_announce_goals(before)


func _announce_goals(before: Array[Goal]) -> void:
	var titles: PackedStringArray = []
	for goal: Goal in goals.reached(progress, catalog):
		if goal not in before:
			titles.append(goal.title)
	session.hud.show_goals(titles)


## New goals, and what the points of this ride opened in the garage.
func _show_rewards(before: Array[Goal]) -> void:
	_announce_goals(before)
	session.hud.show_opened(garage.opened_between(_points_shown, points()))
	_points_shown = points()


func _on_run_ended(metres: int) -> void:
	var before: Array[Goal] = goals.reached(progress, catalog)
	var is_farthest: bool = metres > progress.best_run()
	if progress.record_run(_day, metres) and session.recording.is_complete():
		session.recording.save(_ghost_path())
		session.adopt_rival(session.recording)
	var style: int = session.tricks.score
	session.hud.show_style_result(style, progress.best_style(DailyCourse.ID),
			progress.record_style(DailyCourse.ID, style))
	session.hud.show_run_result(progress.best_run(_day), progress.best_run(), is_farthest)
	_show_rewards(before)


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
	_look_for_new_chapter()
	_leave(_ride_next)


func _has_next() -> bool:
	return _index == LONG_ROAD or _index + 1 < catalog.levels.size()
