class_name GarageCatalog
extends Resource
## Every bike and paint, in the order they open.

const MODEL: String = "bike"
const PAINT: String = "paint"

@export var models: Array[BikeModel] = []
@export var paints: Array[BikePaint] = []


## The chosen bike, or the first one if nothing valid was chosen.
func model_for(progress: PlayerProgress) -> BikeModel:
	for model: BikeModel in models:
		if model.id == progress.choice(MODEL):
			return model
	return models[0]


func paint_for(progress: PlayerProgress) -> BikePaint:
	for paint: BikePaint in paints:
		if paint.id == progress.choice(PAINT):
			return paint
	return paints[0]


## How many bikes and paints opened between two medal counts.
func opened_between(before: int, after: int) -> PackedStringArray:
	var titles: PackedStringArray = []
	for item: Resource in (models as Array) + (paints as Array):
		var needed: int = item.get("needed")
		if needed > before and needed <= after:
			titles.append(item.get("title"))
	return titles
