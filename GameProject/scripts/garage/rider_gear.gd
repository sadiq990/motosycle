class_name RiderGear
extends Resource
## What the rider wears. It changes only the looks: the hit shapes stay the same
## for everyone, so ears, horns, and plumes never touch anything.

enum Helmet { PEAK, RACER, SCOUT, FOX, KNIGHT, ASTRONAUT, VIKING }

@export var id: StringName = &""
@export var title: String = ""
## Points that open it.
@export var needed: int = 0
@export var helmet: Helmet = Helmet.PEAK
@export var trousers: Color = Color("1b2a30")
## The arm and leg on the far side.
@export var far: Color = Color("2f4a50")
@export var boots: Color = Color("f0e9db")
## Something loose that trails in the wind.
@export var has_scarf: bool = false
@export var has_tail: bool = false
@export var has_pack: bool = false
## A steel plate on the shoulder, or fur if the helmet has horns.
@export var has_shoulder: bool = false
