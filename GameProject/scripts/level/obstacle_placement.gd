class_name ObstaclePlacement
extends Resource
## Puts an obstacle scene on the track. Obstacle origins are at their base.

@export var scene: PackedScene
@export var x: float = 0.0
## Height above the ground, for stacking.
@export var lift: float = 0.0
