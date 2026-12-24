class_name StuntPark
extends Resource
## A run of ramps and trampolines that is ridden for points and not for time.

## Names the park in the progress file. Never change it after release.
@export var id: StringName = &""
@export var title: String = ""
@export var idea: String = ""
@export var sky: SkyPalette
## Pieces of StuntCourse from start to finish. "|" is a gate.
@export var pieces: PackedStringArray = []
@export_group("Points for medals")
@export var gold: int = 0
@export var silver: int = 0
@export var bronze: int = 0


func medal_for(points: int) -> LevelData.Medal:
	if points <= 0:
		return LevelData.Medal.NONE
	for medal: LevelData.Medal in [LevelData.Medal.GOLD, LevelData.Medal.SILVER, LevelData.Medal.BRONZE]:
		if points >= points_for(medal):
			return medal
	return LevelData.Medal.NONE


func points_for(medal: LevelData.Medal) -> int:
	return [0, bronze, silver, gold][medal]
