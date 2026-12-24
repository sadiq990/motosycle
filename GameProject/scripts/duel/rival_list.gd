class_name RivalList
extends Resource
## Every rival, from the slowest to the fastest, and the rules that open them.

@export var rivals: Array[Rival] = []
## Levels to pass, finished or skipped, before the first rival shows up.
@export var needs: int = 3
## Lost duels after which the next rival rides anyway, so nobody gets stuck.
@export var patience: int = 5
## Points for the garage for each rival beaten.
@export var reward: int = 2


func is_open(index: int, progress: PlayerProgress, passed_levels: int) -> bool:
	if index < 0 or index >= rivals.size() or passed_levels < needs:
		return false
	if index == 0:
		return true
	var before: StringName = rivals[index - 1].level_id()
	return progress.has_won(before) or progress.losses(before) >= patience


func beaten_count(progress: PlayerProgress) -> int:
	return rivals.filter(func(rival: Rival) -> bool:
			return progress.has_won(rival.level_id())).size()


func points(progress: PlayerProgress) -> int:
	return beaten_count(progress) * reward


## The first open rival who has not been beaten, or -1.
func next_to_meet(progress: PlayerProgress, passed_levels: int) -> int:
	for i: int in rivals.size():
		if (is_open(i, progress, passed_levels)
				and not progress.has_won(rivals[i].level_id())):
			return i
	return -1
