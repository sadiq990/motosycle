class_name LevelCatalog
extends Resource
## Every level in the game, in playing order.

@export var levels: Array[LevelData] = []
## Number of levels before the fire chapter.
@export var first_chapter: int = 10
## The fire chapter opens after this many levels, finished or skipped, so nobody
## has to beat the hardest rock level to see it.
@export var fire_needs: int = 5
## Number of levels before the winter chapter, and how many open it.
@export var winter_chapter: int = 15
@export var winter_needs: int = 8


## The level is open from the start, or because the one before it is behind
## the player: finished or skipped.
func is_unlocked(index: int, progress: PlayerProgress) -> bool:
	if index == first_chapter and passed_count(progress) >= fire_needs:
		return true
	if index == winter_chapter and passed_count(progress) >= winter_needs:
		return true
	return index == 0 or progress.is_passed(levels[index - 1].id)


## The first levels of the chapters that open early.
func chapters() -> PackedInt32Array:
	return [first_chapter, winter_chapter]


func passed_count(progress: PlayerProgress) -> int:
	return levels.filter(func(level: LevelData) -> bool:
			return progress.is_passed(level.id)).size()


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
			points += progress.medal(level)
	return points


func finished_count(progress: PlayerProgress) -> int:
	return levels.filter(func(level: LevelData) -> bool:
			return progress.is_finished(level.id)).size()
