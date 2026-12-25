class_name PlayerProgress
extends RefCounted
## Best times, crashes, and skipped levels, saved in one small file on the
## device. Levels are stored by name, so reordering them keeps the results.

## Crashes on an unfinished level before the game offers to skip it.
const SKIP_AFTER: int = 10
const RUNS: String = "last_light"
const GARAGE: String = "garage"
const FEATS: String = "feats"

var _path: String
var _file := ConfigFile.new()


func _init(path: String) -> void:
	_path = path
	if FileAccess.file_exists(path) and _file.load(path) != OK:
		push_warning("Progress could not be read. Starting fresh.")
		_file.clear()


## Best time in seconds, or zero if the level was never finished.
func best_time(id: StringName) -> float:
	var value: Variant = _file.get_value(id, "best_time", 0.0)
	return value if value is float and is_finite(value) and value > 0.0 else 0.0


func is_finished(id: StringName) -> bool:
	return best_time(id) > 0.0 or _is_set(id, "finished")


## The best medal ever earned, also on an earlier shape of the level.
func medal(level: LevelData) -> LevelData.Medal:
	var kept: Variant = _file.get_value(level.id, "medal", 0)
	var earned: int = clampi(kept, 0, LevelData.Medal.GOLD) if kept is int else 0
	if best_time(level.id) > 0.0:
		earned = maxi(earned, level.medal_for(best_time(level.id)))
	return earned as LevelData.Medal


## Call it for every level before showing results. When a level has a new shape,
## the player keeps the finish and the medal, and the best time starts over:
## nobody could beat a time from a shorter track.
func follow_revision(level: LevelData) -> void:
	var saved: Variant = _file.get_value(level.id, "revision", 1)
	if saved is int and saved >= level.revision:
		return
	var seconds: float = best_time(level.id)
	if seconds > 0.0:
		_file.set_value(level.id, "medal", int(level.former_medal_for(seconds)))
		_file.set_value(level.id, "finished", true)
		_file.set_value(level.id, "former_time", seconds)
		_file.erase_section_key(level.id, "best_time")
	_file.set_value(level.id, "revision", level.revision)
	_save()


## Finished or skipped. Either one opens the next level.
func is_passed(id: StringName) -> bool:
	return is_finished(id) or _is_set(id, "skipped")


## True once the level was finished without going back to a checkpoint.
func is_clean(id: StringName) -> bool:
	return _is_set(id, "clean")


## True once the player has finished, skipped, or crashed in this level.
func has_tried(id: StringName) -> bool:
	return is_passed(id) or _crashes(id) > 0


func can_skip(id: StringName) -> bool:
	return not is_passed(id) and _crashes(id) >= SKIP_AFTER


## Returns true if this is the best time so far.
func record_finish(id: StringName, seconds: float, was_clean: bool) -> bool:
	var is_best: bool = best_time(id) == 0.0 or seconds < best_time(id)
	if is_best:
		_file.set_value(id, "best_time", seconds)
	if was_clean:
		_file.set_value(id, "clean", true)
	_save()
	return is_best


## True once the player has crossed the line before this rival.
func has_won(id: StringName) -> bool:
	return _is_set(id, "won")


## Duels lost to this rival, or runs in this park that ended in a fall.
func losses(id: StringName) -> int:
	var value: Variant = _file.get_value(id, "losses", 0)
	return maxi(value, 0) if value is int else 0


func record_duel(id: StringName, has_won_now: bool) -> void:
	if has_won_now:
		_file.set_value(id, "won", true)
		_save()
	else:
		record_loss(id)


func record_loss(id: StringName) -> void:
	_file.set_value(id, "losses", losses(id) + 1)
	_save()


## Best style score, or zero.
func best_style(id: StringName) -> int:
	var value: Variant = _file.get_value(id, "best_style", 0)
	return maxi(value, 0) if value is int else 0


## Returns true if this is the best style score so far.
func record_style(id: StringName, points: int) -> bool:
	if points <= best_style(id):
		return false
	_file.set_value(id, "best_style", points)
	_save()
	return true


## Farthest Last Light ride in metres, on one day or, without a day, ever.
func best_run(day: String = "") -> int:
	if not day.is_empty() and _file.get_value(RUNS, "day", "") != day:
		return 0
	var value: Variant = _file.get_value(RUNS, "best" if day.is_empty() else "day_best", 0)
	return maxi(value, 0) if value is int else 0


## Returns true if this is the farthest ride of the day.
func record_run(day: String, metres: int) -> bool:
	var is_best: bool = metres > best_run(day)
	if not is_best:
		return false
	_file.set_value(RUNS, "best", maxi(metres, best_run()))
	_file.set_value(RUNS, "day", day)
	_file.set_value(RUNS, "day_best", metres)
	_save()
	return true


## The most the player ever managed of something, such as flips in one jump.
func feat(kind: String) -> int:
	var value: Variant = _file.get_value(FEATS, kind, 0)
	return maxi(value, 0) if value is int else 0


func record_feat(kind: String, amount: int) -> void:
	if amount > feat(kind):
		_file.set_value(FEATS, kind, amount)
		_save()


## The first long road that is not behind the player yet, counted from 1.
func next_road() -> int:
	var number: int = 1
	while is_passed(DailyCourse.road_id(number)):
		number += 1
	return number


## The chosen bike or paint, or an empty name.
func choice(kind: String) -> StringName:
	var value: Variant = _file.get_value(GARAGE, kind, "")
	return StringName(value) if value is String else &""


func choose(kind: String, id: StringName) -> void:
	_file.set_value(GARAGE, kind, String(id))
	_save()


func record_crash(id: StringName) -> void:
	_file.set_value(id, "crashes", _crashes(id) + 1)
	_save()


func skip(id: StringName) -> void:
	_file.set_value(id, "skipped", true)
	_save()


func _crashes(id: StringName) -> int:
	var value: Variant = _file.get_value(id, "crashes", 0)
	return value if value is int else 0


func _is_set(id: StringName, key: String) -> bool:
	var value: Variant = _file.get_value(id, key, false)
	return value is bool and value


## Writes beside the old file and then swaps, so being closed halfway through
## cannot damage earlier results.
func _save() -> void:
	var fresh: String = _path + ".new"
	var error: Error = _file.save(fresh)
	if error == OK:
		error = DirAccess.rename_absolute(fresh, _path)
	if error != OK:
		push_warning("Progress was not saved: %s" % error_string(error))
