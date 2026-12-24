class_name BikeModel
extends Resource
## One bike to choose: how it handles, sounds, and looks. All bikes share the
## same wheels, frame shape, and hit shapes, so every track fits every bike.

@export var id: StringName = &""
@export var title: String = ""
@export var idea: String = ""
## Medal points that open it.
@export var needed: int = 0
@export var tuning: BikeTuning
@export var engine_pitch: float = 1.0
@export_group("Body")
@export var tail: PackedVector2Array = [
	Vector2(-74, -36), Vector2(-48, -28), Vector2(-10, -20), Vector2(-10, -8),
	Vector2(-30, -11), Vector2(-52, -23)]
@export var shroud: PackedVector2Array = [
	Vector2(-14, -19), Vector2(4, -29), Vector2(28, -27), Vector2(38, -19),
	Vector2(30, 1), Vector2(18, 7), Vector2(8, -6), Vector2(-12, -7)]
@export var fender: PackedVector2Array = [
	Vector2(36, -21), Vector2(62, -21), Vector2(88, -8), Vector2(86, -5),
	Vector2(60, -14), Vector2(37, -13)]
