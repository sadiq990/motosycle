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
