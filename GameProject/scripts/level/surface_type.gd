class_name SurfaceType
extends Resource
## One kind of ground. Looks and grip stay together so they cannot disagree.

@export var title: String = ""
## Godot uses the lower of this and the tire friction (1.3).
@export var friction: float = 1.2
@export var edge_color: Color = Color("2f4a50")
@export var edge_width: float = 6.0
## Loose stones below the edge, so grip is not signalled by color alone.
@export var has_pebbles: bool = false
## Draws cracks instead of grass.
@export var is_slick: bool = false
## Touching it with a wheel ends the ride.
@export var is_deadly: bool = false
## Lava if it is deadly, otherwise ground with glowing cracks.
@export var is_hot: bool = false
## Drifts below a thick white edge instead of grass.
@export var is_snow: bool = false
@export var dust_color: Color = Color("d8ccb7")
## How much loose material there is, from 0 to 1. Sets dust and tire noise.
@export_range(0.0, 1.0) var dust: float = 0.5
