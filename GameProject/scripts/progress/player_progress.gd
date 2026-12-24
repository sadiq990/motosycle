class_name PlayerProgress
extends RefCounted
## Best times, crashes, and skipped levels, saved in one small file on the
## device. Levels are stored by name, so reordering them keeps the results.

## Crashes on an unfinished level before the game offers to skip it.
const SKIP_AFTER: int = 10
const RUNS: String = "last_light"
const GARAGE: String = "garage"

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
	return best_time(id) > 0.0


## Finished or skipped. Either one opens the next level.
func is_passed(id: StringName) -> bool:
	return is_finished(id) or _is_set(id, "skipped")


## True once the level was finished without going back to a checkpoint.
func is_clean(id: StringName) -> bool:
	return _is_set(id, "clean")


func can_skip(id: StringName) -> bool:
	return not is_passed(id) and _crashes(id) >= SKIP_AFTER


## Returns true if this is the best time so far.
func record_finish(id: StringName, seconds: float, was_clean: bool) -> bool:
	var is_best: bool = not is_finished(id) or seconds < best_time(id)
	if is_best:
		_file.set_value(id, "best_time", seconds)
	if was_clean:
		_file.set_value(id, "clean", true)
	_save()
	return is_best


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
