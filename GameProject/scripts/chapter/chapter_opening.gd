class_name ChapterOpening
extends Node2D
## Shown once when a new chapter opens: the player's own bike rides into the new
## country while the volcano rises or the northern lights come up.

## Ride the first level of the chapter.
signal ride_chosen
## Go on with what the player was about to do.
signal later_chosen

const BIKE_SCENE: PackedScene = preload("res://scenes/bike/motorcycle.tscn")
const ROCK: SurfaceType = preload("res://resources/surfaces/rock.tres")
const SNOW: SurfaceType = preload("res://resources/surfaces/snow.tres")
const FIRE_SKY: SkyPalette = preload("res://resources/skies/ember.tres")
const WINTER_SKY: SkyPalette = preload("res://resources/skies/polar.tres")
const RISE_TIME: float = 2.6
const TITLE_TIME: float = 0.6
const SPEED: float = 380.0
const LENGTH: float = 60000.0
const HILL: float = 900.0
const VIEW_OFFSET := Vector2(-40, -50)

var is_winter: bool = false
var first_level: String = ""
var model: BikeModel
var paint: BikePaint
var gear: RiderGear
var bike: Motorcycle

var _sky: SkyPalette

@onready var _terrain: Terrain = $Terrain
@onready var _backdrop: Backdrop = $Backdrop
@onready var _camera: Camera2D = $Camera2D


## Call it before adding the screen.
func setup(new_is_winter: bool, new_first_level: String, new_model: BikeModel,
		new_paint: BikePaint, new_gear: RiderGear) -> void:
	is_winter = new_is_winter
	first_level = new_first_level
	model = new_model
	paint = new_paint
	gear = new_gear


func _ready() -> void:
	_terrain.build(_make_stage())
	_sky = (WINTER_SKY if is_winter else FIRE_SKY).duplicate()
	_backdrop.palette = _sky
	_backdrop.camera = _camera
	_backdrop.snow = 0.6 if is_winter else 0.0
	(%ChapterTitle as Label).text = "Winter" if is_winter else "Fire"
	(%Idea as Label).text = ("Thin ice, wind, and avalanches" if is_winter
			else "Lava, hot air, and falling rock")
	(%Ride as Button).text = "Ride %s" % first_level
	(%Ride as Button).pressed.connect(ride_chosen.emit)
	(%Later as Button).pressed.connect(later_chosen.emit)
	(%Ride as Button).grab_focus(true)
	bike = BIKE_SCENE.instantiate()
	if model:
		bike.wear(model, paint, gear)
	bike.position = Vector2(0, _terrain.height_at(0.0) - GameSession.SPAWN_CLEARANCE)
	add_child(bike)
	bike.is_steadied = true
	bike.set_headlight(_sky.darkness())
	_follow()
	_camera.reset_smoothing()
	_rise(0.0)
	var tween: Tween = create_tween().set_parallel()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_method(_rise, 0.0, 1.0, RISE_TIME)
	# Only the words move. The buttons work from the first frame.
	var words: Control = %Words
	words.modulate.a = 0.0
	tween.tween_property(words, "modulate:a", 1.0, TITLE_TIME)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ride_pause"):
		later_chosen.emit()


func _physics_process(_delta: float) -> void:
	var is_near_end: bool = bike.chassis.global_position.x > LENGTH - 3000.0
	bike.set_controls(1.0 if bike.chassis.linear_velocity.x < SPEED and not is_near_end else 0.0,
			1.0 if is_near_end else 0.0, 0.0)


func _process(_delta: float) -> void:
	_follow()


func _follow() -> void:
	_camera.position = bike.chassis.global_position + VIEW_OFFSET


func _rise(share: float) -> void:
	if is_winter:
		_sky.aurora = share * WINTER_SKY.aurora
	else:
		_backdrop.volcano = share
		_backdrop.volcano_x = _camera.position.x


## Long, soft hills. Nobody is meant to steer here.
func _make_stage() -> LevelData:
	var zone := SurfaceZone.new()
	zone.start_x = -3000.0
	zone.surface = SNOW if is_winter else ROCK
	var stage := LevelData.new()
	var points: PackedVector2Array = [Vector2(-3000, 0), Vector2(600, 0)]
	var x: float = 600.0 + HILL
	while x < LENGTH:
		points.append(Vector2(x, 45.0 * sin(x * 0.0021) + 25.0 * sin(x * 0.0047)))
		x += HILL
	stage.points = points
	stage.zones = [zone]
	return stage
