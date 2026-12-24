class_name FallingSky
extends RefCounted
## Turns the light left into a sky, from day through dusk to night. The sky is
## the clock: the player can feel the time without reading a number.

const SKIES: Array[SkyPalette] = [
	preload("res://resources/skies/day.tres"), preload("res://resources/skies/late.tres"),
	preload("res://resources/skies/dusk.tres"), preload("res://resources/skies/night.tres")]
## Share of the light gone at which each sky is reached.
const TIMES: Array[float] = [0.0, 0.35, 0.7, 1.0]
## How quickly the sky follows, in 1/s, so a gate brightens it without a jump.
const RATE: float = 1.6

const DARK: float = 0.6

var _shown: float = 0.0


func advance(light: Daylight, delta: float) -> SkyPalette:
	var gone: float = clampf(1.0 - light.left / Daylight.START, 0.0, 1.0)
	_shown = lerpf(_shown, gone, 1.0 - exp(-RATE * delta))
	return at(_shown)


## True once dark text would be hard to read on the sky.
func is_dark() -> bool:
	return _shown > DARK


static func at(gone: float) -> SkyPalette:
	for i: int in range(1, SKIES.size()):
		if gone <= TIMES[i]:
			return SKIES[i - 1].blend(SKIES[i], inverse_lerp(TIMES[i - 1], TIMES[i], gone))
	return SKIES[SKIES.size() - 1]
