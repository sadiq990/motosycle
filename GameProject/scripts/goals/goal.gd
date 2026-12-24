class_name Goal
extends Resource
## One thing to aim for, beside the medals.

## Best values the game keeps for the player. New ones go to the end, because
## the numbers are stored in goals.tres.
enum Measure { FLIPS, CHAIN, WHEELIE, STYLE, LAST_LIGHT, ROADS, CLEAN_ROADS, LEVELS, GOLDS }

@export var title: String = ""
## What to do, in one short line.
@export var task: String = ""
@export var measure: Measure = Measure.FLIPS
@export var amount: int = 1


## How far the player is, never more than the amount.
func progress_of(progress: PlayerProgress, catalog: LevelCatalog) -> int:
	return clampi(_value(progress, catalog), 0, amount)


func is_reached(progress: PlayerProgress, catalog: LevelCatalog) -> bool:
	return _value(progress, catalog) >= amount


func _value(progress: PlayerProgress, catalog: LevelCatalog) -> int:
	match measure:
		Measure.FLIPS:
			return progress.feat("flips")
		Measure.CHAIN:
			return progress.feat("chain")
		Measure.WHEELIE:
			return progress.feat("wheelie")
		Measure.STYLE:
			var best: int = progress.feat("style")
			for level: LevelData in catalog.levels:
				best = maxi(best, progress.best_style(level.id))
			return best
		Measure.LAST_LIGHT:
			return progress.best_run()
		Measure.ROADS:
			return progress.feat("roads")
		Measure.CLEAN_ROADS:
			return progress.feat("clean_roads")
		Measure.LEVELS:
			return catalog.finished_count(progress)
		Measure.GOLDS:
			return catalog.levels.filter(func(level: LevelData) -> bool:
					return progress.medal(level) == LevelData.Medal.GOLD).size()
	return 0
