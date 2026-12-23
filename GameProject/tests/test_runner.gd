extends SceneTree
## Headless physics tests. Runs every test, or only those named after `--`.
## Exit code 0 means every requested test finished and passed.
##
##   godot --headless --fixed-fps 60 --path GameProject --script res://tests/test_runner.gd

const TICKS: int = 240
## 44 pt on the shortest iPhone screen, 375 pt high, in interface units.
const MIN_TOUCH: float = 82.0
const TESTS: PackedStringArray = [
	"settles_at_rest", "accelerates_without_flipping", "brakes_to_a_stop",
	"brake_holds_on_slope", "leans_in_air", "conserves_angular_momentum",
	"reports_landing", "survives_hard_landing", "crashes_on_head_contact",
	"frame_contact_is_not_a_crash", "restart_is_clean", "keyboard_controls_the_bike",
	"grip_differs_by_surface", "checkpoint_retry", "finish_completes_the_level",
	"rider_shapes_follow_lean", "loose_props_do_not_crash_the_rider",
	"restart_resets_obstacles", "panel_fits_screens", "autopilot_rides_test_track",
	"autopilot_rides_proving_ground", "loose_props_clear_away",
	"finishes_from_checkpoint_one", "finishes_from_checkpoint_two",
	"finishes_from_checkpoint_three", "slow_rider_finishes",
	"crash_throws_the_rider", "retry_removes_the_thrown_rider", "dust_follows_the_surface",
	"dust_stays_within_its_pool", "camera_shake_settles", "sounds_loop_and_have_no_clipping",
	"clock_does_not_jitter",
	"touch_pads_press_actions", "touch_survives_crash_and_pause", "swapped_touch_sides",
	"pause_stops_everything", "app_switch_pauses_the_ride", "settings_are_saved",
	"settings_take_effect", "safe_area_margins"]

var _failures: int = 0
var _checks: int = 0
var _world: Node2D
var _bike_scene: PackedScene


func _initialize() -> void:
	await process_frame
	_bike_scene = load("res://scenes/bike/motorcycle.tscn")
	var requested: PackedStringArray = OS.get_cmdline_user_args()
	if requested.is_empty():
		requested = TESTS
	# A process id can repeat, so an old file could belong to another run.
	DirAccess.remove_absolute(_settings_path())
	for test: String in requested:
		_world = Node2D.new()
		root.add_child(_world)
		var finished: Variant = await call("_test_" + test)
		if finished != true:
			_failures += 1
			printerr("FAIL %s: did not finish" % test)
		_world.queue_free()
		await process_frame
		# The audio thread runs in real time and needs a moment to let go.
		for i: int in 10:
			OS.delay_msec(20)
			await process_frame
	DirAccess.remove_absolute(_settings_path())
	print("Results: %d checks, %d failed" % [_checks, _failures])
	quit(1 if _failures > 0 or _checks == 0 else 0)


func _test_settles_at_rest() -> bool:
	var bike: Motorcycle = _spawn_on_flat()
	await _seconds(3.0)
	_check("both wheels touch", bike.rear_wheel.is_grounded and bike.front_wheel.is_grounded)
	_check_range("resting speed", bike.chassis.linear_velocity.length(), 0.0, 2.0)
	_check_range("resting angle deg", bike.chassis.rotation_degrees, -5.0, 5.0)
	_check_range("rear sag ratio", bike.rear_wheel.compression / bike.rear_wheel.travel, 0.1, 0.45)
	_check_range("front sag ratio", bike.front_wheel.compression / bike.front_wheel.travel, 0.1, 0.45)
	return true


func _test_accelerates_without_flipping() -> bool:
	var bike: Motorcycle = _spawn_on_flat()
	await _seconds(1.0)
	bike.set_controls(1.0, 0.0, 0.0)
	var steepest: float = 0.0
	for i: int in 3 * TICKS:
		await physics_frame
		steepest = minf(steepest, bike.chassis.rotation_degrees)
		if i == TICKS:
			_check_range("speed after 1 s", bike.forward_speed(), 350.0, 900.0)
	_check_range("speed after 3 s", bike.forward_speed(), 750.0, 1100.0)
	_check_range("largest wheelie deg", steepest, -35.0, 0.0)
	_check("did not crash", not bike.is_crashed)
	return true


func _test_brakes_to_a_stop() -> bool:
	var bike: Motorcycle = _spawn_on_flat()
	await _seconds(0.5)
	bike.set_controls(1.0, 0.0, 0.0)
	await _seconds(2.0)
	var start: float = bike.chassis.global_position.x
	bike.set_controls(0.0, 1.0, 0.0)
	await _seconds(2.5)
	_check_range("speed after braking", bike.chassis.linear_velocity.length(), 0.0, 8.0)
	_check_range("braking distance", bike.chassis.global_position.x - start, 100.0, 900.0)
	_check("did not go over the bars", not bike.is_crashed)
	return true


func _test_brake_holds_on_slope() -> bool:
	_add_ground([Vector2(-3000, 1050), Vector2(3000, -1050)])
	var bike: Motorcycle = _spawn(Vector2(0, -90))
	bike.rotation = Vector2(3000, -1050).angle()
	bike.set_controls(0.0, 1.0, 0.0)
	await _seconds(1.5)
	var start: Vector2 = bike.chassis.global_position
	await _seconds(2.0)
	_check_range("creep in 2 s", start.distance_to(bike.chassis.global_position), 0.0, 12.0)
	return true


func _test_leans_in_air() -> bool:
	for direction: float in [-1.0, 1.0]:
		var bike: Motorcycle = _spawn(Vector2(direction * 1000.0, 0))
		bike.set_controls(0.0, 0.0, direction)
		await _seconds(0.5)
		_check_range("rotation for lean %d" % int(direction),
				bike.chassis.angular_velocity * direction, 1.5, 6.0)
	return true


## With drag off, spinning up the wheel must rotate the chassis the other way
## and leave the total angular momentum of the three bodies unchanged.
func _test_conserves_angular_momentum() -> bool:
	var bike: Motorcycle = _spawn(Vector2.ZERO, func(tuning: BikeTuning) -> void:
		tuning.air_rotation_drag = 0.0
		tuning.aero_drag = 0.0)
	await _seconds(0.5)
	var before: float = _angular_momentum(bike)
	bike.set_controls(1.0, 0.0, 0.0)
	await _seconds(0.7)
	_check("throttle pitches the nose up", bike.chassis.angular_velocity < -0.1)
	var wheel_share: float = absf(bike.rear_wheel.angular_velocity * bike.rear_wheel.inertia)
	_check_range("momentum drift ratio",
			absf(_angular_momentum(bike) - before) / wheel_share, 0.0, 0.1)
	return true


func _test_reports_landing() -> bool:
	_add_flat_ground()
	var bike: Motorcycle = _spawn(Vector2(0, -380))
	var landings: Array[Vector2] = []
	bike.landed.connect(func(speed: float, time: float) -> void: landings.append(Vector2(speed, time)))
	await _seconds(2.5)
	_check("landed at least once", not landings.is_empty())
	if not landings.is_empty():
		# A 300 px fall under 1100 px/s2 takes 0.74 s and ends at 812 px/s.
		_check_range("impact speed", landings[0].x, 740.0, 860.0)
		_check_range("air time", landings[0].y, 0.66, 0.8)
	_check("survived", not bike.is_crashed)
	return true


func _test_survives_hard_landing() -> bool:
	_add_flat_ground()
	var bike: Motorcycle = _spawn(Vector2(0, -1500))
	for body: RigidBody2D in [bike.chassis, bike.rear_wheel, bike.front_wheel]:
		body.linear_velocity.x = 900.0
	var deepest: float = -INF
	var separation: float = 0.0
	for i: int in 4 * TICKS:
		await physics_frame
		deepest = maxf(deepest, maxf(
				bike.rear_wheel.global_position.y, bike.front_wheel.global_position.y))
		separation = maxf(separation, _joint_error(bike))
	_check_range("deepest axle, ground at 0", deepest, -40.0, 0.0)
	_check_range("joint error px", separation, 0.0, 14.0)
	_check("state is finite", bike.chassis.global_position.is_finite())
	return true


func _test_crashes_on_head_contact() -> bool:
	_add_flat_ground()
	var bike: Motorcycle = _spawn(Vector2(0, -200), Callable(), PI)
	var count: Array[int] = [0]
	bike.crashed.connect(func() -> void: count[0] += 1)
	await _seconds(2.0)
	_check("crashed exactly once", count[0] == 1)
	bike.set_controls(1.0, 0.0, 0.0)
	_check("controls are cut", is_zero_approx(bike.throttle))
	return true


## Straddling a sharp crest rests the frame on the ground without a crash.
func _test_frame_contact_is_not_a_crash() -> bool:
	_add_ground([Vector2(-2000, 0), Vector2(-45, 0), Vector2(0, -64), Vector2(45, 0), Vector2(2000, 0)])
	var bike: Motorcycle = _spawn(Vector2(0, -110))
	var frame_touched: bool = false
	for i: int in TICKS:
		await physics_frame
		frame_touched = frame_touched or bike.chassis.get_contact_count() > 0
	_check("frame touched the crest", frame_touched)
	_check("no crash", not bike.is_crashed)
	return true


func _test_restart_is_clean() -> bool:
	var session: GameSession = load("res://scenes/main.tscn").instantiate()
	_world.add_child(session)
	await _seconds(1.0)
	var rest: Vector2 = session.bike.chassis.global_position
	for attempt: int in 20:
		Input.action_press(&"ride_accelerate")
		await _seconds(0.4)
		session.bike.crash()
		Input.action_release(&"ride_accelerate")
		session.restart()
		await physics_frame
	await _seconds(1.0)
	_check_range("position after 20 restarts",
			rest.distance_to(session.bike.chassis.global_position), 0.0, 1.0)
	_check("clock reset", is_zero_approx(session.elapsed))
	_check("ready to ride", not session.bike.is_crashed)
	_check("one bike in the scene", session.find_children("*", "Motorcycle", false, false).size() == 1)
	return true


## Sends real key events through the input map to the bike.
func _test_keyboard_controls_the_bike() -> bool:
	var session: GameSession = _start_session("proving_ground")
	await _seconds(0.5)
	_send_key(KEY_UP, true)
	_send_key(KEY_LEFT, true)
	await _seconds(0.1)
	_check("Up opens the throttle", is_equal_approx(session.bike.throttle, 1.0))
	_check("Left leans back", is_equal_approx(session.bike.lean, -1.0))
	_send_key(KEY_UP, false)
	_send_key(KEY_LEFT, false)
	_send_key(KEY_DOWN, true)
	_send_key(KEY_RIGHT, true)
	await _seconds(0.1)
	_check("Down brakes", is_equal_approx(session.bike.brake, 1.0))
	_check("Right leans forward", is_equal_approx(session.bike.lean, 1.0))
	_check("released throttle closes", is_zero_approx(session.bike.throttle))
	_send_key(KEY_DOWN, false)
	_send_key(KEY_RIGHT, false)
	var old_bike: Motorcycle = session.bike
	_send_key(KEY_R, true)
	_send_key(KEY_R, false)
	await _seconds(0.1)
	_check("R restarts", session.bike != old_bike)
	return true


func _test_grip_differs_by_surface() -> bool:
	var speeds: Dictionary[String, float] = {}
	var lane: float = 0.0
	for title: String in ["rock", "gravel", "ice"]:
		var type: SurfaceType = load("res://resources/surfaces/%s.tres" % title)
		_add_ground([Vector2(-2000, lane), Vector2(20000, lane)], type.friction)
		var bike: Motorcycle = _spawn(Vector2(0, lane - 82.0))
		await _seconds(0.5)
		bike.set_controls(1.0, 0.0, 0.0)
		await _seconds(1.0)
		speeds[title] = bike.forward_speed()
		lane += 2000.0
	print("INFO speed after 1 s: %s" % speeds)
	_check("gravel is slower than rock", speeds["gravel"] < speeds["rock"] * 0.9)
	_check("ice is slower than gravel", speeds["ice"] < speeds["gravel"] * 0.7)
	_check("ice still moves", speeds["ice"] > 60.0)
	return true


func _test_checkpoint_retry() -> bool:
	var session: GameSession = _start_session("proving_ground")
	Input.action_press(&"ride_accelerate")
	await _seconds(0.5)
	Input.action_release(&"ride_accelerate")
	session.bike.crash()
	_check("offers a full retry first", _button(session, "Primary").text == "Try again")
	session.retry()
	_check("without a checkpoint, retry restarts", is_zero_approx(session.elapsed))
	session.elapsed = 9.0
	# Jumping past two checkpoints at once must count both.
	session.course.update_progress(session.level.checkpoints[1] + 1.0)
	session.bike.crash()
	_check("offers the checkpoint", _button(session, "Primary").text == "Back to checkpoint")
	_check("offers a full restart", _button(session, "Secondary").visible)
	_button(session, "Primary").pressed.emit()
	await _seconds(1.0)
	_check_range("distance from checkpoint", absf(
			session.bike.chassis.global_position.x - session.level.checkpoints[1]), 0.0, 5.0)
	_check_range("bike is upright, deg", absf(session.bike.chassis.rotation_degrees), 0.0, 5.0)
	_check("clock was kept", session.elapsed >= 9.0)
	_check("ride is no longer clean", not session.is_clean)
	session.restart()
	await _seconds(0.5)
	_check_range("restart returns to start", absf(session.bike.chassis.global_position.x), 0.0, 5.0)
	_check("restart clears the ride", session.is_clean and is_zero_approx(session.elapsed)
			and not session.course.has_checkpoint())
	return true


func _test_finish_completes_the_level() -> bool:
	var session: GameSession = _start_session("proving_ground")
	session.elapsed = 12.345
	session.course.update_progress(session.level.finish_x - 1.0)
	_check("not finished before the line", not session.is_finished)
	session.course.update_progress(session.level.finish_x)
	_check("finished at the line", session.is_finished)
	var title: Label = session.find_child("PanelTitle", true, false)
	_check("shows the time", title.text == Hud.format_time(12.345))
	Input.action_press(&"ride_accelerate")
	await _seconds(0.3)
	Input.action_release(&"ride_accelerate")
	_check("clock stopped", is_equal_approx(session.elapsed, 12.345))
	_check("controls are off", is_zero_approx(session.bike.throttle))
	session.bike.crash()
	_check("a late crash keeps the result", title.text == Hud.format_time(12.345))
	_check("time rounds up cleanly", Hud.format_time(59.999) == "1:00.00")
	session.retry()
	_check("ride again starts over", not session.is_finished and is_zero_approx(session.elapsed))
	return true


func _test_rider_shapes_follow_lean() -> bool:
	for direction: float in [-1.0, 1.0]:
		var bike: Motorcycle = _spawn(Vector2(direction * 1000.0, 0))
		var rest: Vector2 = bike.chassis.head.position
		bike.set_controls(0.0, 0.0, direction)
		await _seconds(0.3)
		_check_range("head travel for lean %d" % int(direction),
				(bike.chassis.head.position.x - rest.x) * direction, 11.0, 13.0)
		_check("head matches the drawing",
				bike.chassis.head.position.is_equal_approx(RiderPose.head(bike.rider_lean)))
	return true


## Loose props may hit the rider without a crash. Solid ground may not.
func _test_loose_props_do_not_crash_the_rider() -> bool:
	_add_flat_ground()
	var bike: Motorcycle = _spawn(Vector2(0, -82))
	await _seconds(0.5)
	var crate: RigidBody2D = load("res://scenes/obstacles/crate.tscn").instantiate()
	crate.position = Vector2(4, -320)
	_world.add_child(crate)
	var touched: bool = false
	for i: int in TICKS:
		await physics_frame
		touched = touched or crate in bike.chassis.get_colliding_bodies()
	_check("crate hit the rider", touched)
	_check("no crash", not bike.is_crashed)
	return true


func _test_restart_resets_obstacles() -> bool:
	var session: GameSession = _start_session("proving_ground")
	await _seconds(1.0)
	var before: PackedVector2Array = _loose_positions(session)
	_check("has loose obstacles", before.size() == 4)
	for body: RigidBody2D in _loose_bodies(session):
		body.apply_central_impulse(Vector2(300, -200))
	await _seconds(0.5)
	_check("obstacles moved", _loose_positions(session)[0].distance_to(before[0]) > 20.0)
	session.restart()
	await _seconds(1.0)
	var after: PackedVector2Array = _loose_positions(session)
	var worst: float = 0.0
	for i: int in before.size():
		worst = maxf(worst, before[i].distance_to(after[i]))
	_check_range("largest offset after restart", worst, 0.0, 1.0)
	return true


## The base height is 720, so these are the sizes phones and tablets really give.
## The last size has the margins of an iPhone with a notch.
func _test_panel_fits_screens() -> bool:
	var screens: Dictionary[Vector2i, Vector4] = {
		Vector2i(1280, 720): Vector4.ZERO, Vector2i(1280, 960): Vector4.ZERO,
		Vector2i(1560, 720): Vector4(108, 0, 108, 39)}
	for size: Vector2i in screens:
		var viewport := SubViewport.new()
		viewport.size = size
		_world.add_child(viewport)
		var session: GameSession = load("res://scenes/main.tscn").instantiate()
		session.settings_path = _settings_path()
		viewport.add_child(session)
		var margins: Vector4 = screens[size]
		var hud: Hud = session.get_node("Hud")
		(session.find_child("SafeArea", true, false) as SafeArea).apply(margins)
		hud.use_touch()
		var safe := Rect2(margins.x, margins.y, size.x - margins.x - margins.z,
				size.y - margins.y - margins.w)
		await process_frame
		var pads: TouchControls = session.find_child("TouchControls", true, false)
		for is_large: bool in [false, true]:
			pads.is_large = is_large
			for pad: int in 4:
				var area: Rect2 = pads.pad_rect(pad)
				area.position += pads.global_position
				_check("pad %d fits %s" % [pad, size], safe.encloses(area))
		session.course.update_progress(session.level.checkpoints[0])
		session.bike.crash()
		# The panel slides up while it appears.
		for i: int in 15:
			await process_frame
		_check_layout(session, safe, "crash panel at %s" % size)
		session.pause()
		await process_frame
		await process_frame
		_check_layout(session.find_child("PauseMenu", true, false), safe, "pause menu at %s" % size)
		session.resume()
		viewport.queue_free()
	return true


## Buttons and text stay inside, and buttons are large enough for a thumb.
func _check_layout(parent: Node, safe: Rect2, title: String) -> void:
	var problems: PackedStringArray = []
	for node: Node in parent.find_children("*", "Control", true, false):
		var control := node as Control
		if not control.is_visible_in_tree() or not (control is Button or control is Label
				or control is Slider or control is PanelContainer):
			continue
		var area: Rect2 = control.get_global_rect()
		if not safe.encloses(area):
			problems.append("%s is outside: %s" % [control.name, area])
		if control is Button and minf(area.size.x, area.size.y) < MIN_TOUCH:
			problems.append("%s is too small: %s" % [control.name, area.size])
	_check("%s %s" % [title, problems], problems.is_empty())


func _test_autopilot_rides_test_track() -> bool:
	return await _ride_with_autopilot("test_track")


func _test_autopilot_rides_proving_ground() -> bool:
	return await _ride_with_autopilot("proving_ground")


func _test_finishes_from_checkpoint_one() -> bool:
	return await _finish_from(1, 620.0)


func _test_finishes_from_checkpoint_two() -> bool:
	return await _finish_from(2, 620.0)


func _test_finishes_from_checkpoint_three() -> bool:
	return await _finish_from(3, 620.0)


func _test_slow_rider_finishes() -> bool:
	return await _finish_from(0, 350.0)


func _test_crash_throws_the_rider() -> bool:
	_add_flat_ground()
	var bike: Motorcycle = _spawn(Vector2(0, -82))
	await _seconds(0.5)
	bike.set_controls(1.0, 0.0, 0.0)
	await _seconds(1.0)
	var speed: float = bike.chassis.linear_velocity.x
	var seated: PackedVector2Array = (
			bike.chassis.global_transform * RiderPose.joints(bike.rider_lean))
	bike.crash()
	await physics_frame
	var worst: float = 0.0
	for i: int in seated.size():
		worst = maxf(worst, seated[i].distance_to(bike.ragdoll.joints()[i]))
	_check_range("jump from the seated pose px", worst, 0.0, 12.0)
	await _seconds(0.1)
	var thrown: RigidBody2D = bike.ragdoll.find_children("*", "RigidBody2D", true, false)[0]
	_check_range("keeps the bike's speed", thrown.linear_velocity.x / speed, 0.7, 1.3)
	var stretch: float = 0.0
	var lowest: float = -INF
	for i: int in 3 * TICKS:
		await physics_frame
		var joints: PackedVector2Array = bike.ragdoll.joints()
		stretch = maxf(stretch, absf(joints[0].distance_to(joints[3]) - 25.0))
		for joint: Vector2 in joints:
			lowest = maxf(lowest, joint.y)
	_check_range("limb stretch px", stretch, 0.0, 8.0)
	_check_range("comes to rest px/s", thrown.linear_velocity.length(), 0.0, 20.0)
	_check_range("stays above ground", lowest, -40.0, 3.0)
	return true


func _test_retry_removes_the_thrown_rider() -> bool:
	var session: GameSession = _start_session("proving_ground")
	await _seconds(0.5)
	# Retrying in the same frame as the crash must not leave a rider behind.
	session.bike.crash()
	session.retry()
	await _seconds(0.1)
	_check("no rider after an instant retry", session.bike.ragdoll == null)
	session.bike.crash()
	await _seconds(0.3)
	_check("rider is thrown", session.bike.ragdoll != null)
	session.retry()
	await _seconds(0.1)
	_check("no bodies are left", session.find_children("*", "RiderRagdoll", true, false).is_empty()
			and session.bike.ragdoll == null)
	return true


func _test_dust_follows_the_surface() -> bool:
	var session: GameSession = _start_session("proving_ground")
	await _seconds(1.0)
	var effects: RideEffects = session.bike.get_node("Effects")
	_check("no dust at rest", effects.active_count() == 0)
	_check("rock is reported", session.bike.rear_wheel.surface().title == "Rock")
	Input.action_press(&"ride_accelerate")
	await _seconds(1.0)
	Input.action_release(&"ride_accelerate")
	_check("dust under power", effects.active_count() > 0)
	session.course.update_progress(session.level.checkpoints[0])
	session.retry()
	session.bike.position.x += 400.0
	await _seconds(0.5)
	_check("gravel is reported", session.bike.rear_wheel.surface().title == "Gravel")
	return true


func _test_dust_stays_within_its_pool() -> bool:
	var bike: Motorcycle = _spawn_on_flat()
	var effects: RideEffects = bike.get_node("Effects")
	await _seconds(0.5)
	for i: int in 40:
		bike.landed.emit(900.0, 1.0)
	_check("pool is full, not larger", effects.active_count() == RideEffects.POOL)
	await _seconds(1.0)
	_check("dust fades completely", effects.active_count() == 0)
	return true


func _test_camera_shake_settles() -> bool:
	var session: GameSession = _start_session("proving_ground")
	await _seconds(0.3)
	var camera: FollowCamera = session.get_node("FollowCamera")
	camera.shake(5.0)
	var largest: float = 0.0
	for i: int in TICKS:
		await physics_frame
		largest = maxf(largest, camera.offset.length())
	_check_range("largest shake px", largest, 3.0, camera.max_shake * sqrt(2.0))
	_check("shake ends exactly", camera.offset == Vector2.ZERO)
	return true


func _test_sounds_loop_and_have_no_clipping() -> bool:
	for title: String in ["engine_loop", "skid_loop", "roll_loop", "land", "crash",
			"checkpoint", "finish"]:
		var sound: AudioStreamWAV = load("res://assets/audio/%s.wav" % title)
		var data: PackedByteArray = sound.data
		var loudest: int = 0
		var steepest: int = 0
		var previous: int = data.decode_s16(0)
		for i: int in range(0, data.size() - 1, 2):
			var sample: int = data.decode_s16(i)
			loudest = maxi(loudest, absi(sample))
			steepest = maxi(steepest, absi(sample - previous))
			previous = sample
		_check("%s does not clip" % title, loudest < 32000)
		if title.ends_with("_loop"):
			_check("%s loops" % title, sound.loop_mode == AudioStreamWAV.LOOP_FORWARD)
			_check("%s has no seam" % title,
					absi(data.decode_s16(0) - previous) <= steepest)
		else:
			_check("%s ends quietly" % title, absi(previous) < 700)
	return true


func _test_clock_does_not_jitter() -> bool:
	var session: GameSession = _start_session("proving_ground")
	await process_frame
	var clock: Label = session.find_child("Time", true, false)
	var font: Font = clock.get_theme_font("font")
	_check("uses the project font", font.get_font_name().begins_with("Barlow"))
	print("INFO font: %s" % font.get_font_name())
	var widths: Dictionary[float, bool] = {}
	for digit: int in 10:
		widths[font.get_string_size(str(digit).repeat(8), HORIZONTAL_ALIGNMENT_LEFT, -1, 48).x] = true
	_check("all digits have one width", widths.size() == 1)
	return true


func _test_loose_props_clear_away() -> bool:
	_add_flat_ground()
	var bike: Motorcycle = _spawn(Vector2(0, -82))
	var crate: LooseProp = load("res://scenes/obstacles/crate.tscn").instantiate()
	crate.position = Vector2(400, 0)
	_world.add_child(crate)
	await _seconds(1.0)
	_check("an untouched prop stays", crate.visible and crate.collision_layer != 0)
	bike.set_controls(1.0, 0.0, 0.0)
	await _seconds(3.0)
	_check("a hit prop is gone", not crate.visible and crate.collision_layer == 0)
	return true


## A level is unfair if any checkpoint, or low speed, can leave the rider stuck.
func _finish_from(checkpoint: int, speed: float) -> bool:
	var session: GameSession = _start_session("proving_ground")
	if checkpoint > 0:
		session.course.update_progress(session.level.checkpoints[checkpoint - 1])
		session.retry()
	await _seconds(0.5)
	var autopilot := Autopilot.new(session)
	autopilot.target_speed = speed
	autopilot.max_speed = speed + 180.0
	session.rider = autopilot
	var ticks: int = 0
	while ticks < 40 * TICKS and not session.bike.is_crashed and not session.is_finished:
		await physics_frame
		ticks += 1
	print("INFO stopped at x=%.0f after %.1fs" % [
			session.bike.chassis.global_position.x, float(ticks) / TICKS])
	_check("finished", session.is_finished)
	return true


## The autopilot must finish without a crash.
func _ride_with_autopilot(track: String) -> bool:
	var session: GameSession = _start_session(track)
	await _seconds(0.5)
	session.rider = Autopilot.new(session)
	var bike: Motorcycle = session.bike
	var error: float = 0.0
	var air: float = 0.0
	var ticks: int = 0
	while ticks < 40 * TICKS and not bike.is_crashed and not session.is_finished:
		await physics_frame
		ticks += 1
		error = maxf(error, _joint_error(bike))
		air = maxf(air, bike.air_time)
	print("INFO %s x=%.3f time=%.3fs longest air=%.2fs" % [
			track, bike.chassis.global_position.x, session.elapsed, air])
	_check("finished", session.is_finished)
	_check("did not crash", not bike.is_crashed)
	_check_range("longest jump s", air, 0.3, 2.0)
	_check_range("joint error px", error, 0.0, 14.0)
	return true


func _test_touch_pads_press_actions() -> bool:
	var session: GameSession = _start_session("proving_ground")
	await _seconds(0.3)
	var pads: TouchControls = session.find_child("TouchControls", true, false)
	_check("hidden until a touch", not pads.visible)
	_touch(0, _pad(pads, 3), true)
	_touch(0, _pad(pads, 3), false)
	_check("shown after a touch", pads.visible)
	_touch(0, _pad(pads, 3), true)
	_touch(1, _pad(pads, 0), true)
	await _seconds(0.1)
	_check("two thumbs work together", is_equal_approx(session.bike.throttle, 1.0)
			and is_equal_approx(session.bike.lean, -1.0))
	_drag(1, _pad(pads, 1))
	await _seconds(0.1)
	_check("sliding changes the lean", is_equal_approx(session.bike.lean, 1.0))
	_drag(1, Vector2(1200, 100))
	await _seconds(0.1)
	_check("a thumb stays on its side", is_equal_approx(session.bike.lean, 1.0)
			and is_zero_approx(session.bike.brake))
	_touch(0, _pad(pads, 3), false)
	_touch(1, Vector2(1200, 100), false)
	await _seconds(0.1)
	_check("lifting releases", is_zero_approx(session.bike.throttle)
			and is_zero_approx(session.bike.lean))
	_touch(2, Vector2(1200, 40), true)
	await _seconds(0.1)
	_check("the top belongs to buttons", is_zero_approx(session.bike.throttle))
	_touch(2, Vector2(1200, 40), false)
	return true


func _test_touch_survives_crash_and_pause() -> bool:
	var session: GameSession = _start_session("proving_ground")
	var hud: Hud = session.get_node("Hud")
	hud.use_touch()
	await _seconds(0.3)
	var pads: TouchControls = session.find_child("TouchControls", true, false)
	_touch(0, _pad(pads, 3), true)
	_check("pressed", Input.is_action_pressed(&"ride_accelerate"))
	session.bike.crash()
	_check("a crash releases the pad", not Input.is_action_pressed(&"ride_accelerate"))
	session.retry()
	_check("a held thumb works after a retry", Input.is_action_pressed(&"ride_accelerate"))
	session.pause()
	_check("a pause releases the pad", not Input.is_action_pressed(&"ride_accelerate"))
	_touch(0, _pad(pads, 3), false)
	session.resume()
	_check("a thumb lifted during a pause stays lifted",
			not Input.is_action_pressed(&"ride_accelerate"))
	_touch(0, _pad(pads, 3), true)
	session.free()
	_check("leaving releases the pad", not Input.is_action_pressed(&"ride_accelerate"))
	return true


func _test_swapped_touch_sides() -> bool:
	var pads := TouchControls.new()
	_world.add_child(pads)
	pads.size = Vector2(1280, 720)
	for is_swapped: bool in [false, true]:
		pads.is_swapped = is_swapped
		var actions: Array[StringName] = []
		for pad: int in 4:
			actions.append(pads.action_of(pad))
		_check("each action has one pad", pads.LEAN.all(func(a: StringName) -> bool:
				return a in actions) and pads.PEDALS.all(func(a: StringName) -> bool:
				return a in actions))
		_check("gas is on the outer edge of the chosen side",
				pads.action_of(0 if is_swapped else 3) == &"ride_accelerate")
		_check("lean back is left of lean forward",
				pads.action_of(2 if is_swapped else 0) == &"ride_lean_back")
	for is_large: bool in [false, true]:
		pads.is_large = is_large
		_check("pads do not overlap", not pads.pad_rect(1).intersects(pads.pad_rect(2)))
		_check("pads are at least 44 pt", pads.pad_rect(0).size.x >= MIN_TOUCH)
	return true


func _test_pause_stops_everything() -> bool:
	var session: GameSession = _start_session("proving_ground")
	Input.action_press(&"ride_accelerate")
	await _seconds(0.5)
	_send_key(KEY_ESCAPE, true)
	_send_key(KEY_ESCAPE, false)
	await physics_frame
	var menu: PauseMenu = session.get_node("Hud").pause_menu
	_check("Esc opens the menu", menu.visible and paused)
	_check("no checkpoint, no way back to one", not _button(session, "Back").visible)
	var clock: float = session.elapsed
	var place: Vector2 = session.bike.chassis.global_position
	await _seconds(0.5)
	_check("clock and bike stand still", session.elapsed == clock
			and session.bike.chassis.global_position == place)
	_send_key(KEY_ESCAPE, true)
	_send_key(KEY_ESCAPE, false)
	await _seconds(0.2)
	_check("Esc closes the menu", not menu.visible and not paused)
	_check("the ride goes on", session.bike.chassis.global_position.x > place.x)
	Input.action_release(&"ride_accelerate")
	session.course.update_progress(session.level.checkpoints[0])
	session.pause()
	_check("offers the checkpoint", _button(session, "Back").visible)
	_button(session, "Back").pressed.emit()
	await _seconds(0.1)
	_check("menu returns to the checkpoint", not paused
			and session.bike.chassis.global_position.x > 2000.0)
	session.pause()
	_button(session, "RestartLevel").pressed.emit()
	await _seconds(0.1)
	_check("menu restarts the level", not paused
			and session.bike.chassis.global_position.x < 100.0)
	return true


func _test_app_switch_pauses_the_ride() -> bool:
	var session: GameSession = _start_session("proving_ground")
	await _seconds(0.3)
	session.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check("nothing to pause before the start", not paused)
	Input.action_press(&"ride_accelerate")
	await _seconds(0.3)
	Input.action_release(&"ride_accelerate")
	session.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	_check("leaving the app pauses", paused)
	session.free()
	_check("closing the level unpauses", not paused)
	return true


func _test_settings_are_saved() -> bool:
	var path: String = _settings_path()
	var first := GameSettings.new(path)
	_check("defaults", is_equal_approx(first.volume, 0.8) and first.vibration
			and first.camera_shake and not first.large_controls and not first.swap_sides)
	first.change(&"volume", 0.35)
	first.change(&"swap_sides", true)
	first.save()
	var second := GameSettings.new(path)
	_check("values return", is_equal_approx(second.volume, 0.35) and second.swap_sides)
	var file := ConfigFile.new()
	file.set_value("settings", "volume", "loud")
	file.set_value("settings", "vibration", false)
	file.save(path)
	var third := GameSettings.new(path)
	_check("a bad value falls back alone", is_equal_approx(third.volume, 0.8)
			and not third.vibration)
	DirAccess.remove_absolute(path)
	return true


func _test_settings_take_effect() -> bool:
	var session: GameSession = load("res://scenes/main.tscn").instantiate()
	var pulses := PulseCounter.new()
	session.settings_path = _settings_path()
	session.haptics = pulses
	_world.add_child(session)
	await _seconds(0.3)
	var camera: FollowCamera = session.get_node("FollowCamera")
	session.pause()
	(session.find_child("Volume", true, false) as HSlider).value = 0.0
	_check("volume zero mutes", AudioServer.is_bus_mute(0))
	(session.find_child("Volume", true, false) as HSlider).value = 0.5
	_check("volume returns", not AudioServer.is_bus_mute(0))
	for title: String in ["Vibration", "CameraShake"]:
		_button(session, title).button_pressed = false
		_check("%s says Off" % title, _button(session, title).text.ends_with("Off"))
	session.resume()
	_check("saved on close", FileAccess.file_exists(session.settings_path))
	var before: int = pulses.count
	session.bike.landed.emit(900.0, 1.0)
	await process_frame
	_check("no vibration or shake when off", pulses.count == before
			and camera.offset == Vector2.ZERO)
	session.settings.change(&"vibration", true)
	session.settings.change(&"camera_shake", true)
	session.bike.landed.emit(100.0, 0.2)
	_check("soft landings are silent", pulses.count == before)
	session.bike.landed.emit(900.0, 1.0)
	await process_frame
	_check("both work when on", pulses.count == before + 1 and camera.offset != Vector2.ZERO)
	DirAccess.remove_absolute(session.settings_path)
	return true


func _test_safe_area_margins() -> bool:
	# iPhone 15 in landscape: 2556x1179 pixels at 3 pixels per point.
	var margins: Vector4 = SafeArea.margins_for(
			Rect2i(177, 0, 2202, 1116), Vector2i(2556, 1179), Vector2(1561, 720))
	_check("sides", absf(margins.x - 108.1) < 0.5 and absf(margins.z - 108.1) < 0.5)
	_check("top and bottom", is_zero_approx(margins.y) and absf(margins.w - 38.5) < 0.5)
	_check("no information, no margins", SafeArea.margins_for(
			Rect2i(), Vector2i(2556, 1179), Vector2(1561, 720)) == Vector4.ZERO)
	return true


class PulseCounter:
	extends Haptics
	var count: int = 0

	func _vibrate(_milliseconds: int, _strength: float) -> void:
		count += 1


## Tests must never read or change the player's own settings.
func _settings_path() -> String:
	return "user://test_settings_%d.cfg" % OS.get_process_id()


func _pad(pads: TouchControls, index: int) -> Vector2:
	return pads.global_position + pads.pad_rect(index).get_center()


func _touch(finger: int, at: Vector2, is_down: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = finger
	event.position = at
	event.pressed = is_down
	root.push_input(event, true)


func _drag(finger: int, at: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = finger
	event.position = at
	root.push_input(event, true)


func _start_session(track: String) -> GameSession:
	var session: GameSession = load("res://scenes/main.tscn").instantiate()
	session.level = load("res://levels/%s.tres" % track)
	session.settings_path = _settings_path()
	_world.add_child(session)
	return session


func _button(session: GameSession, button_name: String) -> Button:
	return session.find_child(button_name, true, false) as Button


func _loose_bodies(session: GameSession) -> Array[Node]:
	return session.course.find_children("*", "RigidBody2D", false, false)


func _loose_positions(session: GameSession) -> PackedVector2Array:
	var positions: PackedVector2Array = []
	for body: Node in _loose_bodies(session):
		positions.append((body as Node2D).global_position)
	return positions


func _spawn_on_flat() -> Motorcycle:
	_add_flat_ground()
	return _spawn(Vector2(0, -82))


func _spawn(at: Vector2, adjust: Callable = Callable(), angle: float = 0.0) -> Motorcycle:
	var bike: Motorcycle = _bike_scene.instantiate()
	if adjust.is_valid():
		bike.tuning = bike.tuning.duplicate()
		adjust.call(bike.tuning)
	bike.position = at
	bike.rotation = angle
	_world.add_child(bike)
	return bike


func _add_flat_ground() -> void:
	_add_ground([Vector2(-20000, 0), Vector2(20000, 0)])


func _add_ground(points: PackedVector2Array, friction: float = 1.2) -> void:
	var body := StaticBody2D.new()
	var shape := ConcavePolygonShape2D.new()
	var segments: PackedVector2Array = []
	for i: int in points.size() - 1:
		segments.append_array([points[i], points[i + 1]])
	shape.segments = segments
	var collision := CollisionShape2D.new()
	collision.shape = shape
	body.add_child(collision)
	body.physics_material_override = PhysicsMaterial.new()
	body.physics_material_override.friction = friction
	_world.add_child(body)


## Largest distance of either axle from its suspension line, including the stops.
func _joint_error(bike: Motorcycle) -> float:
	return maxf(
			_axle_error(bike, "RearSuspension", bike.rear_wheel),
			_axle_error(bike, "FrontSuspension", bike.front_wheel))


func _axle_error(bike: Motorcycle, joint_name: String, wheel: BikeWheel) -> float:
	var joint: GrooveJoint2D = bike.chassis.get_node(joint_name)
	var local: Vector2 = joint.global_transform.affine_inverse() * wheel.global_position
	return local.distance_to(Vector2(0.0, clampf(local.y, 0.0, joint.length)))


func _angular_momentum(bike: Motorcycle) -> float:
	var bodies: Array[RigidBody2D] = [bike.chassis, bike.rear_wheel, bike.front_wheel]
	var mass: float = 0.0
	var centre := Vector2.ZERO
	var velocity := Vector2.ZERO
	for body: RigidBody2D in bodies:
		mass += body.mass
		centre += body.global_position * body.mass
		velocity += body.linear_velocity * body.mass
	centre /= mass
	velocity /= mass
	var total: float = 0.0
	for body: RigidBody2D in bodies:
		total += body.inertia * body.angular_velocity
		total += body.mass * (body.global_position - centre).cross(body.linear_velocity - velocity)
	return total


func _send_key(key: Key, pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = key
	event.keycode = key
	event.pressed = pressed
	Input.parse_input_event(event)


func _seconds(duration: float) -> void:
	for i: int in roundi(duration * TICKS):
		await physics_frame


func _check(label: String, passed: bool) -> void:
	_checks += 1
	if not passed:
		_failures += 1
	print("%s %s" % ["ok  " if passed else "FAIL", label])


func _check_range(label: String, value: float, low: float, high: float) -> void:
	_check("%s = %.3f (%.3f to %.3f)" % [label, value, low, high], value >= low and value <= high)
