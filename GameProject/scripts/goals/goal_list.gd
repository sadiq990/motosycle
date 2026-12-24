class_name GoalList
extends Resource
## Every goal, in the order shown. Each one is worth a point in the garage.

@export var goals: Array[Goal] = []


func reached(progress: PlayerProgress, catalog: LevelCatalog) -> Array[Goal]:
	return goals.filter(func(goal: Goal) -> bool: return goal.is_reached(progress, catalog))
