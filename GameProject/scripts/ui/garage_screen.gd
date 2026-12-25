class_name GarageScreen
extends Node2D
## Where the player picks a bike, a paint, and an outfit. The bike on show is real:
## it drops in and settles on its own suspension.

signal closed

const BIKE_SCENE: PackedScene = preload("res://scenes/bike/motorcycle.tscn")
const ROCK: SurfaceType = preload("res://resources/surfaces/rock.tres")
const DROP: float = 170.0

var bike: Motorcycle

var _garage: GarageCatalog
var _progress: PlayerProgress
var _points: int = 0
var _cards: Array[GarageCard] = []
var _kind: String = GarageCatalog.MODEL

@onready var _terrain: Terrain = $Terrain
@onready var _back: Button = %Back


## Call it before adding the screen.
func setup(garage: GarageCatalog, progress: PlayerProgress, points: int) -> void:
	_garage = garage
	_progress = progress
	_points = points


func _ready() -> void:
	_terrain.build(_make_stage())
	($Backdrop as Backdrop).camera = $Camera2D
	_back.pressed.connect(closed.emit)
	(%Points as Label).text = "%d points" % _points
	for model: BikeModel in _garage.models:
		_add_card(%Models, GarageCatalog.MODEL, model)
	for paint: BikePaint in _garage.paints:
		_add_card(%Paints, GarageCatalog.PAINT, paint)
	for gear: RiderGear in _garage.gears:
		_add_card(%Gears, GarageCatalog.GEAR, gear)
	for tab: Button in _tabs():
		tab.pressed.connect(show_kind.bind(_tabs()[tab]))
	show_kind(GarageCatalog.MODEL)
	_show_choice()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ride_pause"):
		closed.emit()


func _tabs() -> Dictionary[Button, String]:
	return {%ToModels as Button: GarageCatalog.MODEL, %ToPaints as Button: GarageCatalog.PAINT,
			%ToGears as Button: GarageCatalog.GEAR}


## Shows the bikes, the paints, or the outfits.
func show_kind(kind: String) -> void:
	_kind = kind
	(%Models as Control).visible = kind == GarageCatalog.MODEL
	(%Paints as Control).visible = kind == GarageCatalog.PAINT
	(%Gears as Control).visible = kind == GarageCatalog.GEAR
	for tab: Button in _tabs():
		tab.button_pressed = _tabs()[tab] == kind


func _add_card(row: Control, kind: String, item: Resource) -> void:
	var card := GarageCard.new()
	card.setup(kind, item, _points)
	card.paint = _garage.paint_for(_progress)
	card.pressed.connect(func() -> void:
		_progress.choose(kind, item.get("id"))
		_show_choice())
	row.add_child(card)
	_cards.append(card)


func _show_choice() -> void:
	var model: BikeModel = _garage.model_for(_progress)
	var paint: BikePaint = _garage.paint_for(_progress)
	var gear: RiderGear = _garage.gear_for(_progress)
	for card: GarageCard in _cards:
		card.is_chosen = card.item in [model, paint, gear]
		card.paint = paint
	if is_instance_valid(bike):
		remove_child(bike)
		bike.queue_free()
	bike = BIKE_SCENE.instantiate()
	bike.wear(model, paint, gear)
	bike.position = Vector2(0, -DROP)
	add_child(bike)
	bike.set_controls(0.0, 1.0, 0.0)


func _make_stage() -> LevelData:
	var zone := SurfaceZone.new()
	zone.start_x = -3000.0
	zone.surface = ROCK
	var stage := LevelData.new()
	stage.points = [Vector2(-3000, 0), Vector2(3000, 0)]
	stage.zones = [zone]
	return stage
