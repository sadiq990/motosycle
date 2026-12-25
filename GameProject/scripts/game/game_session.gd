class_name GameSession
extends Node2D
## Owns one ride through a level: spawning, timing, crashing, checkpoints,
## finishing, and pausing.

signal finished(seconds: float, is_clean: bool)
signal crashed
signal next_requested
signal levels_requested
signal title_requested
signal skip_requested
## A Last Light ride is over, after this many metres.
signal run_ended(metres: int)
## A duel is over, this many seconds ahead of the rival, or behind below zero.
signal duel_ended(margin: float)
## A stunt run is over, at the finish or because no fall was left.
signal stunt_ended(points: int, is_complete: bool)

const BIKE_SCENE: PackedScene = preload("res://scenes/bike/motorcycle.tscn")
## Height of the bike's centre of mass above the ground at spawn.
const SPAWN_CLEARANCE: float = 82.0
const FALL_MARGIN: float = 900.0
const HINT_SPEED: float = 250.0
const STALL_SPEED: float = 60.0
const STALL_TIME: float = 2.0
## So is one that rocks at the foot of a climb and gets no farther for this long.
const STUCK_TIME: float = 6.0
const STUCK_STEP: float = 40.0
const VOLCANO_FADE: float = 3000.0
## Pixels past the other rider that count as overtaking, so two riders side by
## side do not swap places all the time.
const CLEAR_LEAD: float = 130.0
## Falls that end a stunt run. Without a limit, trying each jump until it works
## would be the best way to score.
const STUNT_FALLS: int = 3
## After this many falls between the same two checkpoints the game steadies the
## bike until the next one.
const HELP_AFTER: int = 5
const FINISH_BRAKE: float = 0.5
## Landing speed, along the ground normal, that shakes the camera fully.
const FULL_IMPACT: float = 900.0

@export var level: LevelData
## The light left, for a Last Light ride. Null in a level. Set it before adding
## the scene.
var daylight: Daylight
## True on a long road, where the sky changes with the distance. Set it before
## adding the scene.
var is_journey: bool = false
## Shows the tips of the level. Set it before adding the scene.
var teaches: bool = false
## What the player rides and wears. Set them before adding the scene.
var model: BikeModel
var paint: BikePaint
var gear: RiderGear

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
## The opponent of a duel, or null. Set all three before adding the scene.
var opponent: Rival
var opponent_ride: GhostTrack
var opponent_model: BikeModel
## The stunt park being ridden, or null, and the best score in it. Set both
## before adding the scene.
var park: StuntPark
var best_points: int = 0
var falls_left: int = STUNT_FALLS
## This attempt, for whoever wants to keep it.
var recording := GhostTrack.new()
var tricks := TrickTracker.new()
var settings: GameSettings

var _sky := FallingSky.new()
var _has_started: bool = false
## True while the player is in another app or window.
var _is_away: bool = false
var _farthest: float = 0.0
var _shown_along: float = 0.0
## Seconds without progress, for example at the foot of a wall.
var _stalled: float = 0.0
## Seconds without progress since this start, and the farthest place in it.
var _stuck: float = 0.0
var _reached_x: float = 0.0
var _next_tip: int = 0
var _lesson := RidingLesson.new()
## Falls since the last checkpoint. Starting over does not forget them.
var _falls_here: int = 0
## The last speed board, as distance and speed, and how fast the bike passed it.
var _board: Vector2 = Vector2.ZERO
var _board_speed: float = 0.0
## Seconds since the last jump.
var _ground_time: float = 0.0
## The clock of the rival. Unlike the player's, it runs on after the finish.
var _duel_time: float = 0.0
## 1 while the player leads, -1 while the rival does.
var _leader: int = 0
var _is_rival_home: bool = false

@onready var terrain: Terrain = $Terrain
@onready var course: Course = $Course
@onready var _ghost: GhostRider = $GhostRider
@onready var _rival: RivalRider = $RivalRider
@onready var _birds: GroundBirds = $GroundBirds
@onready var _camera: FollowCamera = $FollowCamera
@onready var _backdrop: Backdrop = $Backdrop
@onready var hud: Hud = $Hud
@onready var _checkpoint_sound: AudioStreamPlayer = $CheckpointSound
@onready var _finish_sound: AudioStreamPlayer = $FinishSound
@onready var _trick_sound: AudioStreamPlayer = $TrickSound
@onready var _slow_motion: SlowMotion = $SlowMotion


func _ready() -> void:
	terrain.build(level)
	course.build(level, terrain)
	course.checkpoint_reached.connect(_on_checkpoint_reached)
	course.finish_reached.connect(_on_finish_reached)
	course.ring_taken.connect(_on_ring_taken)
	_backdrop.camera = _camera
	if level.sky:
		_backdrop.palette = level.sky
	_backdrop.snow = level.snow
	_backdrop.volcano_x = (level.volcano.x + level.volcano.y) * 0.5
	_birds.build(level, terrain)
	_ghost.track = rival
	_ghost.outline = _backdrop.palette.ridges[2]
	if opponent:
		_rival.track = opponent_ride
		_rival.title = opponent.title
		_rival.paint = opponent.paint
		if opponent.gear:
			_rival.gear = opponent.gear
		_rival.model = opponent_model
		_rival.engine_pitch = opponent_model.engine_pitch
		_rival.show()
		hud.start_duel(opponent, paint.main if paint else BikePaint.new().main)
	tricks.trick_landed.connect(_on_trick_landed)
	tricks.flip_turned.connect(_on_flip_turned)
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
	hud.pause_menu.title_requested.connect(title_requested.emit)
	settings = GameSettings.new(settings_path)
	settings.changed.connect(_apply_settings)
	hud.pause_menu.setup(settings)
	_apply_settings()
	restart()
	if opponent:
		hud.show_tip("%s: \"%s\"" % [opponent.title, opponent.hello])
	elif not level.idea.is_empty():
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
	if opponent and _has_started and not _is_away:
		_duel_time += delta / Engine.time_scale
	if bike.chassis.global_position.y > terrain.lowest_y() + FALL_MARGIN:
		bike.crash(&"fall")
	for wheel: BikeWheel in [bike.rear_wheel, bike.front_wheel]:
		var surface: SurfaceType = wheel.surface() if wheel.is_grounded else null
		if surface and surface.is_deadly:
			bike.crash(&"liquid")


func _process(delta: float) -> void:
	var speed: float = bike.chassis.linear_velocity.length()
	if daylight:
		_backdrop.palette = _sky.advance(daylight, delta)
		hud.update_run(daylight.left, metres(), speed)
	elif park:
		hud.update_stunt(tricks.score, tricks.pending(), falls_left, speed)
		var at: Vector2 = bike.chassis.global_position
		_camera.height = terrain.height_at(at.x) - at.y - StuntCourse.RIDE_HEIGHT
	else:
		hud.update_ride(elapsed, speed)
	if is_journey:
		_backdrop.palette = JourneySky.at(_along(delta))
	_backdrop.volcano = _volcano_strength()
	_show_tips(delta)
	if daylight or is_journey or opponent or park or level.snow > 0.0 or level.volcano.y > level.volcano.x:
		var darkness: float = _backdrop.palette.darkness()
		_rival.headlight = darkness
		_rival.name_color = Hud.PALE if darkness > 0.0 else Hud.INK
		_rival.name_edge = Hud.INK if darkness > 0.0 else Hud.PALE
		hud.use_pale_text(darkness > 0.0)
		bike.set_headlight(darkness)
	if opponent:
		_show_duel(delta)
	if park == null:
		hud.show_style(tricks.score)
	if settings.ghost:
		_ghost.show_at(elapsed)
	else:
		_ghost.hide()
	if speed > HINT_SPEED:
		hud.hide_hint()


## Moves the rival and tells who leads. Once per frame: a redraw asked for in a
## physics tick is drawn in every tick, four times as often as anyone can see.
func _show_duel(delta: float) -> void:
	_rival.show_at(_duel_time)
	var mine: float = minf(bike.rear_wheel.global_position.x, bike.front_wheel.global_position.x)
	var lead: float = mine - _rival.rear_x()
	var length: float = level.finish_x - level.start_x
	hud.update_duel((mine - level.start_x) / length, (_rival.rear_x() - level.start_x) / length,
			lead, delta)
	if is_finished or not _has_started:
		return
	if not _is_rival_home and _duel_time >= opponent_ride.finish_time:
		_is_rival_home = true
		hud.show_passing("%s is at the finish" % opponent.title)
	elif not _is_rival_home and absf(lead) > CLEAR_LEAD and int(signf(lead)) != _leader:
		# The first gap after the start is not an overtaking.
		if _leader != 0 and not bike.is_crashed:
			hud.show_passing("You pass %s" % opponent.title if lead > 0.0
					else "%s passes you" % opponent.title)
			haptics.checkpoint()
		_leader = int(signf(lead))


## Each tip shows once, just before the place it is about.
func _show_tips(delta: float) -> void:
	if is_finished or bike.is_crashed:
		return
	if _lesson.advance(delta, rider):
		haptics.checkpoint()
		hud.end_lesson(true)
	if (teaches and _next_tip < level.tip_places.size()
			and bike.chassis.global_position.x >= level.tip_places[_next_tip]):
		_lesson.stop()
		hud.end_lesson(false)
		var control: String = (level.tip_controls[_next_tip]
				if _next_tip < level.tip_controls.size() else "")
		if control.is_empty():
			hud.show_tip(level.tip_texts[_next_tip])
		else:
			_lesson.start(level.tip_texts[_next_tip], control)
			hud.show_lesson(_lesson.text, _lesson.control)
		_next_tip += 1


## The volcano rises before its stretch and sinks behind the ridges after it.
func _volcano_strength() -> float:
	var x: float = bike.chassis.global_position.x
	return (smoothstep(level.volcano.x - VOLCANO_FADE, level.volcano.x, x)
			* (1.0 - smoothstep(level.volcano.y, level.volcano.y + VOLCANO_FADE, x))
			if level.volcano.y > level.volcano.x else 0.0)


## Share of the road behind the bike. It follows softly, so a return to a
## checkpoint does not make the sky jump.
func _along(delta: float) -> float:
	var now: float = clampf(inverse_lerp(
			level.start_x, level.finish_x, bike.chassis.global_position.x), 0.0, 1.0)
	_shown_along = lerpf(_shown_along, now, 1.0 - exp(-2.0 * delta))
	return _shown_along


## Starts the level again from the beginning.
func restart() -> void:
	course.reset_progress()
	elapsed = 0.0
	is_finished = false
	is_clean = true
	_has_started = false
	_duel_time = 0.0
	_leader = 0
	_is_rival_home = false
	falls_left = STUNT_FALLS
	recording.clear()
	tricks.reset()
	_farthest = level.start_x
	if daylight:
		daylight.reset()
	_birds.reset()
	_spawn()


## Returns to the last checkpoint with the clock running, or restarts if
## there is none to return to.
func retry() -> void:
	if is_finished or not can_return():
		restart()
		return
	if park and not bike.is_crashed and _has_started:
		# Going back by choice costs a fall too.
		falls_left -= 1
		if falls_left <= 0:
			_end_stunt(false)
			return
	is_clean = false
	tricks.return_to_checkpoint()
	_spawn()


## Last Light has no way back: one ride, as far as it goes.
func can_return() -> bool:
	return daylight == null and (course.has_checkpoint() or park != null)


## Distance ridden so far, in whole metres.
func metres() -> int:
	return floori(maxf(_farthest - level.start_x, 0.0) / Hud.PIXELS_PER_METRE)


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
	hud.pause_menu.open(can_return() and not is_finished, hud.is_touch())
	_update_controls()


func resume() -> void:
	hud.pause_menu.close()
	get_tree().paused = false
	_update_controls()


## The pads show only while they can do something.
func _update_controls() -> void:
	hud.set_controls_active(not (get_tree().paused or is_finished or bike.is_crashed))


func _apply_settings() -> void:
	settings.apply_sound()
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
	if _has_started and not _is_away and (not bike.is_crashed or can_return()):
		# Slow motion must not make a crash cheaper.
		elapsed += delta / Engine.time_scale
		if daylight:
			daylight.spend(delta)
		recording.record(elapsed, bike)
	course.advance_hazards(bike, delta)
	tricks.advance(bike, delta)
	_ground_time = 0.0 if bike.is_airborne else _ground_time + delta
	_watch_boards()
	_watch_for_stall(delta)
	if not bike.is_crashed:
		var rear: float = minf(
				bike.rear_wheel.global_position.x, bike.front_wheel.global_position.x)
		_farthest = maxf(_farthest, rear)
		course.update_progress(rear)
	if daylight and daylight.is_out() and not is_finished:
		_end_run("Night fell")


## Remembers the speed at each board, to explain a crash behind it.
func _watch_boards() -> void:
	var x: float = bike.chassis.global_position.x
	for board: Vector2 in level.signs:
		if board.x > _board.x and x >= board.x and x < board.x + bike.chassis.linear_velocity.x * 0.1:
			_board = board
			_board_speed = bike.chassis.linear_velocity.x


## Only where the ride can go on after a fall, and never against a rival or for
## points.
func _may_help() -> bool:
	return daylight == null and opponent == null and park == null


## A bike that ran out of speed cannot reverse, so the way back is offered.
func _watch_for_stall(delta: float) -> void:
	if not _has_started or bike.is_crashed or not can_return():
		return
	var before: float = _stalled
	_stalled = _stalled + delta if bike.chassis.linear_velocity.x < STALL_SPEED else 0.0
	_stuck += delta
	if bike.chassis.global_position.x > _reached_x + STUCK_STEP:
		_reached_x = bike.chassis.global_position.x
		_stuck = 0.0
	if _stuck >= STUCK_TIME:
		# Counts as standing still from now on, until there is progress again.
		_stalled = maxf(_stalled, STALL_TIME)
	if before < STALL_TIME and _stalled >= STALL_TIME:
		hud.show_stalled()


func is_stalled() -> bool:
	return _stalled >= STALL_TIME


## Replaces the bike with a new one, so no physics state survives an attempt.
func _spawn() -> void:
	if is_instance_valid(bike):
		remove_child(bike)
		bike.queue_free()
	_slow_motion.stop()
	course.reset_obstacles()
	var x: float = course.respawn_x()
	bike = BIKE_SCENE.instantiate()
	tricks.only_forward = park != null
	if model:
		bike.wear(model, paint, gear)
	bike.position = Vector2(x, terrain.height_at(x) - SPAWN_CLEARANCE)
	bike.crashed.connect(_on_bike_crashed)
	bike.landed.connect(_on_bike_landed)
	add_child(bike)
	_birds.bike = bike
	_camera.target = bike.chassis
	_camera.snap_to_target()
	hud.show_riding()
	hud.set_returns_first(is_journey)
	_stalled = 0.0
	_stuck = 0.0
	_reached_x = bike.position.x
	_board = Vector2.ZERO
	_ground_time = 1.0
	if _may_help() and _falls_here >= HELP_AFTER:
		bike.is_steadied = true
		is_clean = false
	if bike.is_steadied and _falls_here == HELP_AFTER:
		hud.show_tip("Your rider now steadies the bike until the next checkpoint")
	elif _lesson.is_active():
		hud.show_lesson(_lesson.text, _lesson.control)
	_update_controls()


func _on_checkpoint_reached(number: int, total: int) -> void:
	_checkpoint_sound.play()
	haptics.checkpoint()
	tricks.save_checkpoint()
	_falls_here = 0
	bike.is_steadied = false
	if daylight:
		_pass_gate(number)
		return
	hud.show_checkpoint(number, total, _lead_at(level.checkpoints[number - 1]))


func _pass_gate(number: int) -> void:
	var gate: float = level.checkpoints[number - 1]
	var before: float = level.checkpoints[number - 2] if number > 1 else level.start_x
	hud.show_light_gained(daylight.pass_gate(gate - before, gate / level.finish_x))


func _end_run(reason: String) -> void:
	is_finished = true
	_update_controls()
	tricks.finish(bike)
	recording.finish_time = elapsed
	hud.show_run_over(metres(), reason, tricks.score)
	run_ended.emit(metres())


func _end_stunt(is_complete: bool) -> void:
	is_finished = true
	_update_controls()
	if is_complete:
		tricks.finish(bike)
	hud.show_stunt_over(park, tricks.score, is_complete, best_points)
	stunt_ended.emit(tricks.score, is_complete)


func _on_ring_taken() -> void:
	tricks.take_ring()
	haptics.checkpoint()
	_trick_sound.pitch_scale = 1.6
	_trick_sound.play()


## Seconds ahead of the ghost at this distance, or not a number without one.
func _lead_at(x: float) -> float:
	var track: GhostTrack = opponent_ride if opponent else (rival if settings.ghost else null)
	if track == null:
		return NAN
	var ghost_time: float = track.time_at(x)
	return ghost_time - elapsed if ghost_time >= 0.0 else NAN


func _on_flip_turned(count: int, points: int) -> void:
	haptics.checkpoint()
	_trick_sound.pitch_scale = pow(2.0, (count - 4) / 6.0)
	_trick_sound.play()
	hud.show_flips(count, points)


func _on_trick_landed(title: String, points: int) -> void:
	haptics.checkpoint()
	bike.celebrate()
	# Each trick in a chain sounds a whole tone higher.
	_trick_sound.pitch_scale = pow(2.0, (tricks.chain() - 1) / 6.0)
	_trick_sound.play()
	hud.show_trick(title, points, daylight.reward_trick(points) if daylight else 0.0)


func _on_bike_landed(impact_speed: float, _air_time: float) -> void:
	_shake(impact_speed / FULL_IMPACT)
	haptics.landing(impact_speed / FULL_IMPACT)


func _on_bike_crashed() -> void:
	_shake(0.9)
	haptics.crash()
	_update_controls()
	if is_finished:
		return
	if settings.camera_shake:
		_slow_motion.start()
	if daylight:
		_end_run("You crashed")
	elif park:
		falls_left -= 1
		if falls_left > 0:
			hud.show_fallen(falls_left)
		else:
			_end_stunt(false)
	else:
		_falls_here += 1
		var at: float = bike.chassis.global_position.x
		hud.show_crashed(can_return(), CrashAdvice.explain(bike, terrain.angle_at(at),
				_ground_time, _board, _board_speed, level.snow > 0.0))
		crashed.emit()


func _on_finish_reached() -> void:
	_finish_sound.play()
	if daylight:
		_end_run("You outran the night")
		return
	if park:
		_end_stunt(true)
		return
	is_finished = true
	_update_controls()
	tricks.finish(bike)
	recording.finish_time = elapsed
	if opponent:
		# Whole hundredths, because that is what the player sees.
		var margin: float = (roundi(opponent_ride.finish_time * 100.0) - roundi(elapsed * 100.0)) / 100.0
		hud.show_duel_over(opponent, elapsed, margin)
		duel_ended.emit(margin)
		return
	hud.show_finished(elapsed, is_clean, level, tricks.score)
	finished.emit(elapsed, is_clean)
