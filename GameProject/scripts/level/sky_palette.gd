class_name SkyPalette
extends Resource
## Time of day and weather for one level. Colors stay cool and pale, so the
## bike remains the only strong color on screen.

@export var top: Color = Color("c9d6d3")
@export var horizon: Color = Color("f0e9db")
## Far to near. The nearest must stay clearly lighter than the ground.
@export var ridges: PackedColorArray = [Color("a9bdbb"), Color("7a9897"), Color("4c6d70")]
@export var mist: Color = Color("e6e6dd")
@export var sun: Color = Color("fbf6ea")
## Position as a share of the screen.
@export var sun_place: Vector2 = Vector2(0.72, 0.3)
## From 0, unseen, to 1. By day the moon waits behind the nearest ridge.
@export var moonlight: float = 0.0
@export var moon_place: Vector2 = Vector2(0.26, 0.92)
@export var stars: float = 0.0
## Northern lights, from 0 to 1.
@export var aurora: float = 0.0

## Skies with a top darker than this need pale text, and a headlight.
const DARK: float = 0.62


## A palette between this one and another.
func blend(other: SkyPalette, weight: float) -> SkyPalette:
	var mixed := SkyPalette.new()
	mixed.top = top.lerp(other.top, weight)
	mixed.horizon = horizon.lerp(other.horizon, weight)
	for i: int in ridges.size():
		mixed.ridges[i] = ridges[i].lerp(other.ridges[i], weight)
	mixed.mist = mist.lerp(other.mist, weight)
	mixed.sun = sun.lerp(other.sun, weight)
	mixed.sun_place = sun_place.lerp(other.sun_place, weight)
	mixed.moonlight = lerpf(moonlight, other.moonlight, weight)
	mixed.moon_place = moon_place.lerp(other.moon_place, weight)
	mixed.stars = lerpf(stars, other.stars, weight)
	mixed.aurora = lerpf(aurora, other.aurora, weight)
	return mixed


## From 0 by day to 1 at night.
func darkness() -> float:
	return clampf(inverse_lerp(DARK, 0.3, top.get_luminance()), 0.0, 1.0)
