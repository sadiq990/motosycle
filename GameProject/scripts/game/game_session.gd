class_name GameSession
extends Node2D
## Owns one ride through a level: spawning, timing, crashing, checkpoints,
## and finishing.

const BIKE_SCENE: PackedScene = preload("res://scenes/bike/motorcycle.tscn")
## Height of the bike's centre of mass above the ground at spawn.
const SPAWN_CLEARANCE: float = 82.0
const FALL_MARGIN: float = 900.0
const HINT_SPEED: float = 250.0
const FINISH_BRAKE: float = 0.5
## Landing speed, along the ground normal, that shakes the camera fully.
const FULL_IMPACT: float = 900.0

@export var level: LevelData

var bike: Motorcycle
var elapsed: float = 0.0
var is_finished: bool = false
## True until the player returns to a checkpoint.
var is_clean: bool = true
## Replaceable, so tests can ride with the autopilot.
var rider: PlayerInput = PlayerInput.new()

var _has_started: bool = false

@onready var terrain: Terrain = $Terrain
@onready var course: Course = $Course
@onready var _camera: FollowCamera = $FollowCamera
@onready var _backdrop: Backdrop = $Backdrop
@onready var _hud: Hud = $Hud
@onready var _checkpoint_sound: AudioStreamPlayer = $CheckpointSound
@onready var _finish_sound: AudioStreamPlayer = $FinishSound


func _ready() -> void:
	terrain.build(level)
	course.build(level, terrain)
	course.checkpoint_reached.connect(_on_checkpoint_reached)
	course.finish_reached.connect(_on_finish_reached)
	_backdrop.camera = _camera
	_hud.restart_requested.connect(restart)
	_hud.retry_requested.connect(retry)
	restart()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ride_restart"):
		restart()
	elif event.is_action_pressed(&"ride_retry"):
		retry()


func _physics_process(delta: float) -> void:
	if is_finished:
		bike.set_controls(0.0, FINISH_BRAKE, 0.0)
	else:
		_ride(delta)
	if bike.chassis.global_position.y > terrain.lowest_y() + FALL_MARGIN:
		bike.crash()


func _process(_delta: float) -> void:
	var speed: float = bike.chassis.linear_velocity.length()
	_hud.update_ride(elapsed, speed)
	if speed > HINT_SPEED:
		_hud.hide_hint()


## Starts the level again from the beginning.
func restart() -> void:
	course.reset_progress()
	elapsed = 0.0
	is_finished = false
	is_clean = true
	_has_started = false
	_spawn()


## Returns to the last checkpoint with the clock running, or restarts if
## there is none to return to.
func retry() -> void:
	if is_finished or not course.has_checkpoint():
		restart()
		return
	is_clean = false
	_spawn()


func _ride(delta: float) -> void:
	bike.set_controls(rider.throttle(), rider.brake(), rider.lean())
	# The clock starts with the first control, not when the level appears.
	if bike.throttle > 0.0 or not is_zero_approx(bike.lean):
		_has_started = true
	# After a checkpoint, time spent crashed counts. Before one, the only way
	# on is a full restart, so the clock can stop.
	if _has_started and (not bike.is_crashed or course.has_checkpoint()):
		elapsed += delta
	if not bike.is_crashed:
		course.update_progress(minf(
				bike.rear_wheel.global_position.x, bike.front_wheel.global_position.x))


## Replaces the bike with a new one, so no physics state survives an attempt.
func _spawn() -> void:
	if is_instance_valid(bike):
		remove_child(bike)
		bike.queue_free()
	course.reset_obstacles()
	var x: float = course.respawn_x()
	bike = BIKE_SCENE.instantiate()
	bike.position = Vector2(x, terrain.height_at(x) - SPAWN_CLEARANCE)
	bike.crashed.connect(_on_bike_crashed)
	bike.landed.connect(_on_bike_landed)
	add_child(bike)
	_camera.target = bike.chassis
	_camera.snap_to_target()
	_hud.show_riding()


func _on_checkpoint_reached(number: int, total: int) -> void:
	_checkpoint_sound.play()
	_hud.show_checkpoint(number, total)


func _on_bike_landed(impact_speed: float, _air_time: float) -> void:
	_camera.shake(impact_speed / FULL_IMPACT)


func _on_bike_crashed() -> void:
	_camera.shake(0.9)
	if not is_finished:
		_hud.show_crashed(course.has_checkpoint())


func _on_finish_reached() -> void:
	is_finished = true
	_finish_sound.play()
	_hud.show_finished(elapsed, is_clean)
