class_name LevelCatalog
extends Resource
## Every level in the game, in playing order.

@export var levels: Array[LevelData] = []


## The level is open from the start, or because the one before it is behind
## the player: finished or skipped.
func is_unlocked(index: int, progress: PlayerProgress) -> bool:
	return index == 0 or progress.is_passed(levels[index - 1].id)


## The first open level that is not finished yet, or -1 if all are finished.
func next_to_ride(progress: PlayerProgress) -> int:
	for i: int in levels.size():
		if is_unlocked(i, progress) and not progress.is_passed(levels[i].id):
			return i
	for i: int in levels.size():
		if not progress.is_finished(levels[i].id):
			return i
	return -1


## One point for bronze, two for silver, three for gold. The garage opens with them.
func medal_points(progress: PlayerProgress) -> int:
	var points: int = 0
	for level: LevelData in levels:
		if progress.is_finished(level.id):
			points += level.medal_for(progress.best_time(level.id))
	return points


func finished_count(progress: PlayerProgress) -> int:
	return levels.filter(func(level: LevelData) -> bool:
			return progress.is_finished(level.id)).size()
