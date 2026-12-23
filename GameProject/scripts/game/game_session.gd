class_name GameSession
extends Node2D
## Owns one attempt at a level: spawning, timing, crashing, and restarting.

const BIKE_SCENE: PackedScene = preload("res://scenes/bike/motorcycle.tscn")
## Height of the bike's centre of mass above the ground at spawn.
const SPAWN_CLEARANCE: float = 82.0
const FALL_MARGIN: float = 900.0
const HINT_SPEED: float = 250.0

@export var level: LevelData

var bike: Motorcycle
var elapsed: float = 0.0

var _input := PlayerInput.new()
var _has_started: bool = false

@onready var terrain: Terrain = $Terrain
@onready var _camera: FollowCamera = $FollowCamera
@onready var _backdrop: Backdrop = $Backdrop
@onready var _hud: Hud = $Hud


func _ready() -> void:
	terrain.build(level)
	_backdrop.camera = _camera
	_hud.restart_requested.connect(restart)
	restart()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ride_restart"):
		restart()


func _physics_process(delta: float) -> void:
	bike.set_controls(_input.throttle(), _input.brake(), _input.lean())
	# The clock starts with the first control, not when the level appears.
	if bike.throttle > 0.0 or not is_zero_approx(bike.lean):
		_has_started = true
	if _has_started and not bike.is_crashed:
		elapsed += delta
	if bike.chassis.global_position.y > terrain.lowest_y() + FALL_MARGIN:
		bike.crash()


func _process(_delta: float) -> void:
	var speed: float = bike.chassis.linear_velocity.length()
	_hud.update_ride(elapsed, speed)
	if speed > HINT_SPEED:
		_hud.hide_hint()


## Replaces the bike with a new one, so no physics state survives an attempt.
func restart() -> void:
	if is_instance_valid(bike):
		remove_child(bike)
		bike.queue_free()
	bike = BIKE_SCENE.instantiate()
	bike.position = Vector2(level.start_x, level.height_at(level.start_x) - SPAWN_CLEARANCE)
	bike.crashed.connect(_hud.show_crashed)
	add_child(bike)
	elapsed = 0.0
	_has_started = false
	_camera.target = bike.chassis
	_camera.snap_to_target()
	_hud.show_riding()
