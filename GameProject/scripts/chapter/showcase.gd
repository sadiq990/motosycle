class_name Showcase
extends Node2D
## A screen behind which the player's own bike rides over soft hills by itself.
## Its scene needs a Terrain, a Backdrop, and a Camera2D.

const BIKE_SCENE: PackedScene = preload("res://scenes/bike/motorcycle.tscn")
const ROCK: SurfaceType = preload("res://resources/surfaces/rock.tres")
const SPEED: float = 380.0
const LENGTH: float = 60000.0
const HILL: float = 900.0
## The ride ends this far before the end of the track.
const RUN_OUT: float = 3000.0

var model: BikeModel
var paint: BikePaint
var gear: RiderGear
var bike: Motorcycle
var ground: SurfaceType = ROCK
## The middle of the view, seen from the bike.
var view_offset := Vector2(-40, -50)

@onready var _terrain: Terrain = $Terrain
@onready var _backdrop: Backdrop = $Backdrop
@onready var _camera: Camera2D = $Camera2D


## Call it before adding the screen.
func wear(new_model: BikeModel, new_paint: BikePaint, new_gear: RiderGear) -> void:
	model = new_model
	paint = new_paint
	gear = new_gear


func _ready() -> void:
	_terrain.build(_make_stage())
	_backdrop.camera = _camera
	bike = BIKE_SCENE.instantiate()
	if model:
		bike.wear(model, paint, gear)
	bike.position = Vector2(0, _terrain.height_at(0.0) - GameSession.SPAWN_CLEARANCE)
	add_child(bike)
	bike.is_steadied = true
	_follow()
	_camera.reset_smoothing()


func _physics_process(_delta: float) -> void:
	var is_near_end: bool = bike.chassis.global_position.x > LENGTH - RUN_OUT
	bike.set_controls(1.0 if bike.chassis.linear_velocity.x < SPEED and not is_near_end else 0.0,
			1.0 if is_near_end else 0.0, 0.0)


func _process(_delta: float) -> void:
	_follow()


func _follow() -> void:
	_camera.position = bike.chassis.global_position + view_offset


## Long, soft hills. Nobody is meant to steer here.
func _make_stage() -> LevelData:
	var zone := SurfaceZone.new()
	zone.start_x = -3000.0
	zone.surface = ground
	var stage := LevelData.new()
	var points: PackedVector2Array = [Vector2(-3000, 0), Vector2(600, 0)]
	var x: float = 600.0 + HILL
	while x < LENGTH:
		points.append(Vector2(x, 45.0 * sin(x * 0.0021) + 25.0 * sin(x * 0.0047)))
		x += HILL
	stage.points = points
	stage.zones = [zone]
	return stage
