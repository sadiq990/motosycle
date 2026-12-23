class_name App
extends Node
## Moves between the level list and a ride, and records results.

const RIDE_SCENE: PackedScene = preload("res://scenes/main.tscn")
const LEVELS_SCENE: PackedScene = preload("res://scenes/ui/level_select.tscn")

@export var catalog: LevelCatalog

## Replaceable before adding to the tree, so tests never touch real results.
var progress_path: String = "user://progress.cfg"
var settings_path: String = "user://settings.cfg"
var ghost_folder: String = "user://ghosts"
var progress: PlayerProgress
var session: GameSession
var level_select: LevelSelect

var _index: int = 0


func _ready() -> void:
	progress = PlayerProgress.new(progress_path)
	show_levels()


func show_levels() -> void:
	_clear()
	level_select = LEVELS_SCENE.instantiate()
	level_select.level_chosen.connect(ride)
	add_child(level_select)
	# "--unlock" opens every level for playtests, without changing the results.
	level_select.setup(catalog, progress, "--unlock" in OS.get_cmdline_user_args())


func ride(index: int) -> void:
	_clear()
	_index = index
	session = RIDE_SCENE.instantiate()
	session.level = catalog.levels[index]
	session.settings_path = settings_path
	session.rival = GhostTrack.load_from(_ghost_path())
	session.finished.connect(_on_finished)
	session.crashed.connect(_on_crashed)
	session.next_requested.connect(_ride_next)
	session.levels_requested.connect(show_levels)
	session.skip_requested.connect(_on_skip_requested)
	add_child(session)


func _clear() -> void:
	for screen: Node in [session, level_select]:
		if is_instance_valid(screen):
			# Out of the tree now, so two rides never share the physics world.
			remove_child(screen)
			screen.queue_free()
	session = null
	level_select = null


func _ride_next() -> void:
	ride(_index + 1)


func _on_finished(seconds: float, is_clean: bool) -> void:
	var id: StringName = catalog.levels[_index].id
	var is_best: bool = progress.record_finish(id, seconds, is_clean)
	session.hud.offer_levels(_has_next(), is_best)
	session.hud.show_style_result(session.tricks.score, progress.best_style(id),
			progress.record_style(id, session.tricks.score))
	_keep_ghost()


## The fastest recorded ride becomes the ghost, also right away for "Ride again".
func _keep_ghost() -> void:
	var ride_track: GhostTrack = session.recording
	if not ride_track.is_complete():
		return
	if session.rival == null or ride_track.finish_time < session.rival.finish_time:
		ride_track.save(_ghost_path())
		session.adopt_rival(ride_track)


func _ghost_path() -> String:
	return ghost_folder.path_join("%s.ghost" % catalog.levels[_index].id)


func _on_crashed() -> void:
	var id: StringName = catalog.levels[_index].id
	progress.record_crash(id)
	if progress.can_skip(id) and _has_next():
		session.hud.offer_skip()


func _on_skip_requested() -> void:
	progress.skip(catalog.levels[_index].id)
	_ride_next()


func _has_next() -> bool:
	return _index + 1 < catalog.levels.size()
