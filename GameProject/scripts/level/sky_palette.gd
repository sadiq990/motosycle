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
	return mixed
