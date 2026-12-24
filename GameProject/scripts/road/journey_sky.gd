class_name JourneySky
extends RefCounted
## The sky of a long road. Distance is the clock: the player rides out by day,
## through sunset and a moonlit night, and reaches the finish at dawn.

const SKIES: Array[SkyPalette] = [
	preload("res://resources/skies/day.tres"), preload("res://resources/skies/late.tres"),
	preload("res://resources/skies/dusk.tres"), preload("res://resources/skies/night.tres"),
	preload("res://resources/skies/midnight.tres"), preload("res://resources/skies/midnight.tres"),
	preload("res://resources/skies/dawn.tres")]
## Share of the road at which each sky is reached.
const PLACES: Array[float] = [0.04, 0.2, 0.32, 0.42, 0.54, 0.8, 0.95]


static func at(along: float) -> SkyPalette:
	if along <= PLACES[0]:
		return SKIES[0]
	for i: int in range(1, SKIES.size()):
		if along <= PLACES[i]:
			return SKIES[i - 1].blend(SKIES[i], inverse_lerp(PLACES[i - 1], PLACES[i], along))
	return SKIES[SKIES.size() - 1]
