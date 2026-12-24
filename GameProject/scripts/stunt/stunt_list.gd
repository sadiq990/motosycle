class_name StuntList
extends Resource
## Every stunt park in playing order, and the rules that open them.

@export var parks: Array[StuntPark] = []
## Levels to pass, finished or skipped, before the first park opens.
@export var needs: int = 3
## Runs ended by crashes after which the next park opens anyway.
@export var patience: int = 5


func is_open(index: int, progress: PlayerProgress, passed_levels: int) -> bool:
	if index < 0 or index >= parks.size() or passed_levels < needs:
		return false
	if index == 0:
		return true
	var before: StringName = parks[index - 1].id
	return progress.is_finished(before) or progress.losses(before) >= patience


## Only a run that reached the finish earns a medal.
func medal(park: StuntPark, progress: PlayerProgress) -> LevelData.Medal:
	return park.medal_for(progress.best_style(park.id))


## One point for bronze, two for silver, three for gold, as in the levels.
func points(progress: PlayerProgress) -> int:
	var sum: int = 0
	for park: StuntPark in parks:
		sum += medal(park, progress)
	return sum


## The first open park that was not finished yet, or -1.
func next_to_ride(progress: PlayerProgress, passed_levels: int) -> int:
	for i: int in parks.size():
		if is_open(i, progress, passed_levels) and not progress.is_finished(parks[i].id):
			return i
	return -1
