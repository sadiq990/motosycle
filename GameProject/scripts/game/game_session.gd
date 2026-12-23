class_name GameSession
extends Node2D
## Owns one ride through a level: spawning, timing, crashing, checkpoints,
## finishing, and pausing.

signal finished(seconds: float, is_clean: bool)
signal crashed
signal next_requested
signal levels_requested
signal skip_requested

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

## Replaceable for the same reason. Set both before adding the scene.
var settings_path: String = "user://settings.cfg"
var haptics: Haptics = Haptics.new()
## The ride to race against, or null. Set it before adding the scene.
var rival: GhostTrack
## This attempt, for whoever wants to keep it.
var recording := GhostTrack.new()
var tricks := TrickTracker.new()
var settings: GameSettings

var _has_started: bool = false
## True while the player is in another app or window.
var _is_away: bool = false

@onready var terrain: Terrain = $Terrain
@onready var course: Course = $Course
@onready var _ghost: GhostRider = $GhostRider
@onready var _birds: GroundBirds = $GroundBirds
@onready var _camera: FollowCamera = $FollowCamera
@onready var _backdrop: Backdrop = $Backdrop
@onready var hud: Hud = $Hud
@onready var _checkpoint_sound: AudioStreamPlayer = $CheckpointSound
@onready var _finish_sound: AudioStreamPlayer = $FinishSound


func _ready() -> void:
	terrain.build(level)
	course.build(level, terrain)
	course.checkpoint_reached.connect(_on_checkpoint_reached)
	course.finish_reached.connect(_on_finish_reached)
	_backdrop.camera = _camera
	if level.sky:
		_backdrop.palette = level.sky
	_birds.build(level, terrain)
	_ghost.track = rival
	_ghost.outline = _backdrop.palette.ridges[2]
	tricks.trick_landed.connect(_on_trick_landed)
	hud.restart_requested.connect(restart)
	hud.retry_requested.connect(retry)
	hud.pause_requested.connect(pause)
	hud.pause_menu.resume_requested.connect(resume)
	hud.pause_menu.retry_requested.connect(func() -> void:
		resume()
		retry())
	hud.pause_menu.restart_requested.connect(func() -> void:
		resume()
		restart())
	hud.next_requested.connect(next_requested.emit)
	hud.levels_requested.connect(levels_requested.emit)
	hud.skip_requested.connect(skip_requested.emit)
	hud.pause_menu.levels_requested.connect(levels_requested.emit)
	settings = GameSettings.new(settings_path)
	settings.changed.connect(_apply_settings)
	hud.pause_menu.setup(settings)
	_apply_settings()
	restart()
	if not level.idea.is_empty():
		hud.show_title(level.title, level.idea)


func _notification(what: int) -> void:
	# A call, a notification, or switching apps must not cost the player a ride.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_APPLICATION_PAUSED:
		_is_away = true
		if is_inside_tree() and _has_started and not is_finished and not bike.is_crashed:
			pause()
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN or what == NOTIFICATION_APPLICATION_RESUMED:
		_is_away = false
	elif what == NOTIFICATION_EXIT_TREE:
		get_tree().paused = false


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ride_restart"):
		restart()
	elif event.is_action_pressed(&"ride_retry"):
		if is_finished:
			hud.press_primary()
		else:
			retry()
	elif event.is_action_pressed(&"ride_pause"):
		pause()


func _physics_process(delta: float) -> void:
	if is_finished:
		bike.set_controls(0.0, FINISH_BRAKE, 0.0)
	else:
		_ride(delta)
	if bike.chassis.global_position.y > terrain.lowest_y() + FALL_MARGIN:
		bike.crash()
	for wheel: BikeWheel in [bike.rear_wheel, bike.front_wheel]:
		var surface: SurfaceType = wheel.surface() if wheel.is_grounded else null
		if surface and surface.is_deadly:
			bike.crash()


func _process(_delta: float) -> void:
	var speed: float = bike.chassis.linear_velocity.length()
	hud.update_ride(elapsed, speed)
	hud.show_style(tricks.score)
	if settings.ghost:
		_ghost.show_at(elapsed)
	else:
		_ghost.hide()
	if speed > HINT_SPEED:
		hud.hide_hint()


## Starts the level again from the beginning.
func restart() -> void:
	course.reset_progress()
	elapsed = 0.0
	is_finished = false
	is_clean = true
	_has_started = false
	recording.clear()
	tricks.reset()
	_birds.reset()
	_spawn()


## Returns to the last checkpoint with the clock running, or restarts if
## there is none to return to.
func retry() -> void:
	if is_finished or not course.has_checkpoint():
		restart()
		return
	is_clean = false
	tricks.return_to_checkpoint()
	_spawn()


## Races against this ride from the next start. It must not change any more, so
## the next attempt records into a new track.
func adopt_rival(track: GhostTrack) -> void:
	rival = track
	_ghost.track = track
	recording = GhostTrack.new()


func pause() -> void:
	if get_tree().paused:
		return
	get_tree().paused = true
	hud.pause_menu.open(course.has_checkpoint() and not is_finished, hud.is_touch())
	_update_controls()


func resume() -> void:
	hud.pause_menu.close()
	get_tree().paused = false
	_update_controls()


## The pads show only while they can do something.
func _update_controls() -> void:
	hud.set_controls_active(not (get_tree().paused or is_finished or bike.is_crashed))


func _apply_settings() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(settings.volume, 0.001)))
	AudioServer.set_bus_mute(0, is_zero_approx(settings.volume))
	haptics.is_enabled = settings.vibration
	hud.apply_settings(settings)


func _shake(strength: float) -> void:
	if settings.camera_shake:
		_camera.shake(strength)


func _ride(delta: float) -> void:
	bike.set_controls(rider.throttle(), rider.brake(), rider.lean())
	# The clock starts with the first control, not when the level appears.
	if bike.throttle > 0.0 or not is_zero_approx(bike.lean):
		_has_started = true
		# Whoever rides is here, even if the system never said the focus returned.
		_is_away = false
	# After a checkpoint, time spent crashed counts. Before one, the only way
	# on is a full restart, so the clock can stop. The crash panel does not pause,
	# so time spent in another app is left out here.
	if _has_started and not _is_away and (not bike.is_crashed or course.has_checkpoint()):
		elapsed += delta
		recording.record(elapsed, bike)
	tricks.advance(bike, delta)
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
	_birds.bike = bike
	_camera.target = bike.chassis
	_camera.snap_to_target()
	hud.show_riding()
	_update_controls()


func _on_checkpoint_reached(number: int, total: int) -> void:
	_checkpoint_sound.play()
	haptics.checkpoint()
	tricks.save_checkpoint()
	hud.show_checkpoint(number, total, _lead_at(level.checkpoints[number - 1]))


## Seconds ahead of the ghost at this distance, or not a number without one.
func _lead_at(x: float) -> float:
	if rival == null or not settings.ghost:
		return NAN
	var ghost_time: float = rival.time_at(x)
	return ghost_time - elapsed if ghost_time >= 0.0 else NAN


func _on_trick_landed(title: String, points: int) -> void:
	haptics.checkpoint()
	hud.show_trick(title, points)


func _on_bike_landed(impact_speed: float, _air_time: float) -> void:
	_shake(impact_speed / FULL_IMPACT)
	haptics.landing(impact_speed / FULL_IMPACT)


func _on_bike_crashed() -> void:
	_shake(0.9)
	haptics.crash()
	_update_controls()
	if not is_finished:
		hud.show_crashed(course.has_checkpoint())
		crashed.emit()


func _on_finish_reached() -> void:
	is_finished = true
	_finish_sound.play()
	_update_controls()
	tricks.finish(bike)
	recording.finish_time = elapsed
	hud.show_finished(elapsed, is_clean, level, tricks.score)
	finished.emit(elapsed, is_clean)
