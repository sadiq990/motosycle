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
	"settings_take_effect", "safe_area_margins",
	"level_first_light", "level_long_shadow", "level_open_air", "level_loose_stone",
	"level_washboard", "level_steps", "level_the_gap", "level_backbone", "level_drop_line",
	"level_ridge_run", "holding_gas_fails_early_levels", "holding_gas_fails_late_levels", "levels_are_well_formed",
	"medals_follow_time", "water_ends_the_ride", "lying_overturned_is_a_crash",
	"hanging_at_an_edge_is_a_crash",
	"progress_is_saved", "levels_unlock_in_order", "app_records_and_moves_on",
	"skip_is_offered_after_ten_crashes", "level_list_fits_screens", "clock_ignores_time_away",
	"credits_show_every_license", "release_settings_agree",
	"lean_stops_after_release", "wheelie_does_not_loop_out", "gas_alone_gets_no_balance",
	"backflip_scores_in_a_real_jump", "tricks_need_a_survived_landing", "ghost_file_is_safe",
	"ghost_follows_the_best_ride", "birds_fly_from_the_bike",
	"daily_track_depends_on_the_day", "daylight_limits_the_ride", "last_light_is_recorded",
	"sky_darkens_with_the_light", "garage_opens_with_medals", "garage_fits_screens",
	"hopper_rides_early_levels", "hopper_rides_late_levels",
	"hauler_rides_early_levels", "hauler_rides_late_levels", "slow_motion_ends",
	"music_loops_and_can_be_off",
	"holding_longer_turns_more_flips", "flips_are_worth_more_each",
	"long_road_passes_through_the_night", "long_road_opens_the_next",
	"slow_riders_fail_speed_pieces", "signs_tell_the_truth",
	"early_levels_need_speed", "late_levels_need_speed", "new_shape_keeps_the_medal",
	"stalled_bike_can_go_back", "balancing_rider_survives_descents",
	"corrections_never_flip", "vent_throws_the_same_way", "every_road_has_a_volcano", "goals_count_and_open_paints",
	"tips_stop_after_a_finish",
	"level_ember_field", "level_outrun", "level_hot_air", "level_fire_rain", "level_crater",
	"holding_gas_fails_fire_levels", "fire_levels_need_speed",
	"hopper_rides_fire_levels", "hauler_rides_fire_levels",
	"lava_chases_and_cools", "hot_air_carries_the_bike", "bombs_hit_who_does_not_dodge",
	"fire_opens_after_five_levels", "clumsy_rider_finishes_early_levels",
	"clumsy_rider_finishes_late_levels", "clumsy_rider_finishes_fire_levels",
	"rescue_brings_the_bike_level", "rival_rides_fit_their_tracks",
	"rivals_open_one_by_one", "duel_is_won_and_lost", "clumsy_rider_beats_the_first_rivals",
	"fast_rider_beats_the_last_rivals", "duels_fit_screens",
	"trampoline_throws_to_the_next", "boost_pad_has_a_limit",
	"rings_need_a_safe_landing", "park_jump_counts_once",
	"stunt_medals_first_parks", "stunt_medals_middle_parks",
	"stunt_medals_moonlight", "stunt_medals_summit", "third_fall_ends_a_stunt_run",
	"parks_open_one_by_one", "stunts_fit_screens",
	"level_first_snow", "level_thin_ice", "level_headwind", "level_avalanche", "level_white_peak",
	"holding_gas_fails_first_winter_levels", "holding_gas_fails_last_winter_levels",
	"winter_levels_need_speed",
	"hopper_rides_winter_levels", "hauler_rides_winter_levels",
	"clumsy_rider_finishes_first_winter_levels", "clumsy_rider_finishes_last_winter_levels",
	"wind_moves_the_landing", "avalanche_follows_the_slope", "thin_ice_breaks_and_slides",
	"winter_opens_after_eight_levels", "rocking_bike_can_go_back",
	"game_opens_with_a_title", "title_leads_everywhere", "title_fits_screens",
	"playtests_open_everything", "lessons_wait_for_the_player", "lesson_lights_its_pad",
	"crashes_are_explained", "help_comes_after_five_falls", "new_chapter_has_an_opening",
	"chapter_opening_fits_screens",
	"outfits_change_only_the_looks", "every_outfit_draws", "rivals_wear_their_own"]

## Speeds that ride each level well, as pairs of distance and target speed.
const PLANS: Dictionary[String, PackedVector2Array] = {
	"first_light": [Vector2(0, 950), Vector2(9320, 950), Vector2(11270, 950)],
	"long_shadow": [
		Vector2(0, 950), Vector2(5400, 950), Vector2(6927, 950), Vector2(10287, 950),
		Vector2(11840, 950)],
	"open_air": [
		Vector2(0, 950), Vector2(3400, 950), Vector2(5742, 950), Vector2(14932, 950),
		Vector2(17324, 950)],
	"loose_stone": [
		Vector2(0, 900), Vector2(4500, 600), Vector2(7400, 900), Vector2(10900, 650),
		Vector2(12840, 540), Vector2(14890, 650)],
	"washboard": [
		Vector2(0, 700), Vector2(3610, 530), Vector2(5610, 700), Vector2(14190, 735),
		Vector2(16582, 700)],
	"steps": [
		Vector2(0, 950), Vector2(6348, 950), Vector2(8448, 950), Vector2(12996, 950),
		Vector2(14556, 950)],
	"the_gap": [
		Vector2(0, 640), Vector2(3500, 700), Vector2(5550, 772), Vector2(7982, 700),
		Vector2(8892, 600), Vector2(9392, 900), Vector2(10692, 900), Vector2(13192, 600),
		Vector2(13692, 800), Vector2(15042, 590), Vector2(17292, 800)],
	"backbone": [
		Vector2(0, 557), Vector2(2560, 579), Vector2(4950, 410), Vector2(5040, 806),
		Vector2(6613, 410), Vector2(8023, 586), Vector2(10533, 497), Vector2(12913, 781),
		Vector2(15355, 497)],
	"drop_line": [
		Vector2(0, 689), Vector2(793, 709), Vector2(2169, 801), Vector2(3321, 856),
		Vector2(4290, 610), Vector2(6590, 856), Vector2(7314, 497), Vector2(8080, 604),
		Vector2(9172, 591), Vector2(11292, 799), Vector2(12236, 733), Vector2(13069, 592),
		Vector2(13313, 819), Vector2(15785, 592)],
	"ridge_run": [
		Vector2(0, 800), Vector2(3460, 834), Vector2(5047, 800), Vector2(9881, 650),
		Vector2(12281, 800), Vector2(17182, 847), Vector2(19674, 800)],
	"ember_field": [Vector2(0, 950)],
	"outrun": [Vector2(0, 950)],
	"hot_air": [Vector2(0, 950)],
	"fire_rain": [
		Vector2(0, 950), Vector2(3350, 560), Vector2(7530, 950), Vector2(15574, 620),
		Vector2(19387, 620), Vector2(22421, 560), Vector2(26061, 950)],
	"crater": [Vector2(0, 950)],
	"first_snow": [Vector2(0, 950)],
	"thin_ice": [Vector2(0, 950)],
	"headwind": [Vector2(0, 950)],
	"avalanche": [Vector2(0, 950)],
	"white_peak": [Vector2(0, 950)],
}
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
				bike.chassis.angular_velocity * direction, 6.0, 18.0)
	return true


## With drag off, spinning up the wheel must rotate the chassis the other way
## and leave the total angular momentum of the three bodies unchanged.
func _test_conserves_angular_momentum() -> bool:
	var bike: Motorcycle = _spawn(Vector2.ZERO, func(tuning: BikeTuning) -> void:
		tuning.air_rotation_drag = 0.0
		tuning.air_settle_drag = 0.0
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


## Hanging on the frame at an edge offers no way on, so it ends the attempt.
func _test_hanging_at_an_edge_is_a_crash() -> bool:
	var session: GameSession = _start_session("the_gap")
	session.bike.position = Vector2(6180, session.terrain.height_at(6180.0) - 86.0)
	session.rider = FullGas.new()
	await _seconds(1.0)
	_check("rocking is allowed for a while", not session.bike.is_crashed)
	await _seconds(5.0)
	_check("then the attempt ends", session.bike.is_crashed)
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
			"checkpoint", "finish", "trick", "bounce"]:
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


func _test_level_first_light() -> bool:
	return await _ride_level("first_light")


func _test_level_long_shadow() -> bool:
	return await _ride_level("long_shadow")


func _test_level_open_air() -> bool:
	return await _ride_level("open_air")


func _test_level_loose_stone() -> bool:
	return await _ride_level("loose_stone")


func _test_level_washboard() -> bool:
	return await _ride_level("washboard")


func _test_level_steps() -> bool:
	return await _ride_level("steps")


func _test_level_the_gap() -> bool:
	return await _ride_level("the_gap")


func _test_level_backbone() -> bool:
	return await _ride_level("backbone")


func _test_level_drop_line() -> bool:
	return await _ride_level("drop_line")


func _test_level_ridge_run() -> bool:
	return await _ride_level("ridge_run")


func _test_level_ember_field() -> bool:
	return await _ride_level("ember_field")


func _test_level_outrun() -> bool:
	return await _ride_level("outrun")


func _test_level_hot_air() -> bool:
	return await _ride_level("hot_air")


func _test_level_fire_rain() -> bool:
	return await _ride_level("fire_rain")


func _test_level_crater() -> bool:
	return await _ride_level("crater")


## Rides the whole level, then from each checkpoint to the next. Together this
## shows that no checkpoint leaves the rider without enough run-up.
func _ride_level(id: String) -> bool:
	var session: GameSession = _start_session(id)
	await _seconds(0.5)
	var pilot := Autopilot.new(session)
	pilot.plan = PLANS[id]
	session.rider = pilot
	var error: float = 0.0
	var ticks: int = 0
	while ticks < 60 * TICKS and not session.bike.is_crashed and not session.is_finished:
		await physics_frame
		ticks += 1
		error = maxf(error, _joint_error(session.bike))
	print("INFO %s x=%.3f time=%.3fs" % [
			id, session.bike.chassis.global_position.x, session.elapsed])
	_check("finished without a crash", session.is_finished and not session.bike.is_crashed)
	_check("earns gold", session.level.medal_for(session.elapsed) == LevelData.Medal.GOLD)
	_check_range("joint error px", error, 0.0, 14.0)
	for i: int in session.level.checkpoints.size():
		var is_last: bool = i == session.level.checkpoints.size() - 1
		var goal: float = (session.level.finish_x if is_last
				else session.level.checkpoints[i + 1])
		session.restart()
		session.course.update_progress(session.level.checkpoints[i])
		session.retry()
		ticks = 0
		while (ticks < 30 * TICKS and not session.bike.is_crashed
				and session.bike.rear_wheel.global_position.x < goal):
			await physics_frame
			ticks += 1
		_check("goes on from checkpoint %d" % (i + 1),
				session.bike.rear_wheel.global_position.x >= goal)
	return true


## Levels 1 and 3 forgive this. The rest must ask for more.
## A start moved slightly changes every later bump, so one lucky run cannot
## decide the result.
func _test_holding_gas_fails_early_levels() -> bool:
	for id: String in ["long_shadow", "loose_stone", "washboard", "steps"]:
		for offset: float in [0.0, 23.0, 46.0]:
			await _ride_with_full_gas(id, offset)
	return true


func _test_holding_gas_fails_late_levels() -> bool:
	for id: String in ["the_gap", "backbone", "drop_line", "ridge_run"]:
		for offset: float in [0.0, 23.0, 46.0]:
			await _ride_with_full_gas(id, offset)
	return true


func _test_holding_gas_fails_fire_levels() -> bool:
	for id: String in ["ember_field", "outrun", "hot_air", "fire_rain", "crater"]:
		for offset: float in [0.0, 23.0, 46.0]:
			await _ride_with_full_gas(id, offset)
	return true


func _ride_with_full_gas(id: String, offset: float) -> void:
	var session: GameSession = _start_session(id)
	session.bike.position.x += offset
	await _seconds(0.5)
	session.rider = FullGas.new()
	var ticks: int = 0
	while ticks < 40 * TICKS and not session.bike.is_crashed and not session.is_finished:
		await physics_frame
		ticks += 1
	_check("%s stops full gas at x=%.0f" % [id, session.bike.chassis.global_position.x],
			session.bike.is_crashed and not session.is_finished)
	session.free()


func _test_levels_are_well_formed() -> bool:
	var catalog: LevelCatalog = load("res://levels/catalog.tres")
	_check("ten levels, five of fire, and five of winter", catalog.levels.size() == 20
			and catalog.first_chapter == 10 and catalog.winter_chapter == 15)
	var ids: Dictionary[StringName, bool] = {}
	for level: LevelData in catalog.levels:
		var problems: PackedStringArray = []
		if level.id.is_empty() or ids.has(level.id):
			problems.append("id is missing or repeated")
		ids[level.id] = true
		if level.title.is_empty() or level.idea.is_empty() or level.sky == null:
			problems.append("title, idea, or sky is missing")
		if not (0.0 < level.gold_time and level.gold_time < level.silver_time
				and level.silver_time < level.bronze_time):
			problems.append("medal times are out of order")
		for i: int in level.points.size() - 1:
			if level.points[i + 1].x <= level.points[i].x:
				problems.append("point %d goes backwards" % (i + 1))
		if level.points[level.points.size() - 1].x < level.finish_x + 2000.0:
			problems.append("the run-out is short")
		var terrain := Terrain.new()
		_world.add_child(terrain)
		terrain.build(level)
		var previous: float = level.start_x
		for x: float in Array(level.checkpoints) + [level.finish_x]:
			if x <= previous:
				problems.append("marker %.0f is out of order" % x)
			previous = x
			var heights: Array = [-90.0, -45.0, 0.0, 45.0, 90.0].map(
					func(offset: float) -> float: return terrain.height_at(x + offset))
			if heights.max() - heights.min() > 4.0:
				problems.append("marker %.0f is not on level ground" % x)
			for placement: ObstaclePlacement in level.obstacles:
				if absf(placement.x - x) < 180.0:
					problems.append("marker %.0f is on an obstacle" % x)
		terrain.queue_free()
		_check("%s %s" % [level.title, problems], problems.is_empty())
	return true


func _test_medals_follow_time() -> bool:
	var level := LevelData.new()
	level.gold_time = 10.0
	level.silver_time = 12.0
	level.bronze_time = 15.0
	_check("gold at the limit, as displayed", level.medal_for(10.004) == LevelData.Medal.GOLD)
	_check("silver just after", level.medal_for(10.01) == LevelData.Medal.SILVER)
	_check("bronze", level.medal_for(15.0) == LevelData.Medal.BRONZE)
	_check("none when slow", level.medal_for(15.01) == LevelData.Medal.NONE)
	_check("none without targets", LevelData.new().medal_for(1.0) == LevelData.Medal.NONE)
	return true


func _test_water_ends_the_ride() -> bool:
	var session: GameSession = _start_session("the_gap")
	for zone: SurfaceZone in session.level.zones:
		if zone.surface.is_deadly:
			session.bike.position.x += zone.start_x + 110.0
			break
	await _seconds(2.0)
	_check("crashed in the water", session.bike.is_crashed)
	return true


func _test_lying_overturned_is_a_crash() -> bool:
	var bike: Motorcycle = _spawn(Vector2.ZERO)
	# Without solid ground near the rider, only the resting rule can apply.
	for body: RigidBody2D in [bike.chassis, bike.rear_wheel, bike.front_wheel]:
		body.freeze = true
	await _seconds(1.5)
	_check("standing still upright is fine", not bike.is_crashed)
	bike.chassis.rotation = PI * 0.75
	await _seconds(0.5)
	_check("a moment upside down is fine", not bike.is_crashed)
	await _seconds(0.5)
	_check("staying there is a crash", bike.is_crashed)
	return true


func _test_progress_is_saved() -> bool:
	var path: String = _progress_path()
	var first := PlayerProgress.new(path)
	_check("starts empty", not first.is_finished(&"a") and first.best_time(&"a") == 0.0)
	_check("first finish is a best", first.record_finish(&"a", 20.0, false))
	_check("a slower one is not", not first.record_finish(&"a", 25.0, true))
	_check("a faster one is", first.record_finish(&"a", 18.5, false))
	first.skip(&"b")
	var second := PlayerProgress.new(path)
	_check("best time returns", is_equal_approx(second.best_time(&"a"), 18.5))
	_check("clean ride is remembered", second.is_clean(&"a"))
	_check("skipped is passed, not finished", second.is_passed(&"b")
			and not second.is_finished(&"b"))
	_check("no temporary file is left", not FileAccess.file_exists(path + ".new"))
	var file := ConfigFile.new()
	file.set_value("a", "best_time", "fast")
	file.set_value("b", "best_time", -4.0)
	file.set_value("c", "best_time", 12.0)
	file.save(path)
	var third := PlayerProgress.new(path)
	_check("bad values are ignored alone", not third.is_finished(&"a")
			and not third.is_finished(&"b") and third.is_finished(&"c"))
	DirAccess.remove_absolute(path)
	return true


func _test_levels_unlock_in_order() -> bool:
	var catalog: LevelCatalog = load("res://levels/catalog.tres")
	var progress := PlayerProgress.new(_progress_path())
	_check("only the first is open", catalog.is_unlocked(0, progress)
			and not catalog.is_unlocked(1, progress))
	_check("the first is next", catalog.next_to_ride(progress) == 0)
	progress.record_finish(catalog.levels[0].id, 30.0, true)
	progress.skip(catalog.levels[1].id)
	_check("finishing and skipping open the next", catalog.is_unlocked(1, progress)
			and catalog.is_unlocked(2, progress) and not catalog.is_unlocked(3, progress))
	_check("next is the first open one", catalog.next_to_ride(progress) == 2)
	for i: int in range(2, catalog.levels.size()):
		progress.record_finish(catalog.levels[i].id, 30.0, true)
	_check("a skipped level comes back at the end", catalog.next_to_ride(progress) == 1)
	progress.record_finish(catalog.levels[1].id, 30.0, true)
	_check("nothing is next when all are done", catalog.next_to_ride(progress) == -1
			and catalog.finished_count(progress) == catalog.levels.size())
	DirAccess.remove_absolute(_progress_path())
	return true


func _test_app_records_and_moves_on() -> bool:
	var app: App = _start_app()
	await process_frame
	var cards: Array[Node] = _level_cards(app.level_select)
	_check("one card per level", cards.size() == app.catalog.levels.size())
	_check("later levels are locked", (cards[1] as LevelCard).disabled
			and not (cards[0] as LevelCard).disabled)
	(cards[0] as LevelCard).pressed.emit()
	await _seconds(0.3)
	_check("one tap starts the ride", app.session != null and app.level_select == null)
	app.session.elapsed = 30.0
	app.session.course.update_progress(app.session.level.finish_x)
	_check("time is recorded", is_equal_approx(app.progress.best_time(&"first_light"), 30.0))
	_check("offers the next level", _button(app.session, "Primary").text == "Next level"
			and _button(app.session, "Secondary").visible and _button(app.session, "Levels").visible)
	_send_key(KEY_SPACE, true)
	_send_key(KEY_SPACE, false)
	await _seconds(0.2)
	_check("the space bar goes to the next level", app.session.level.id == &"long_shadow")
	_check("one ride at a time", app.find_children("*", "GameSession", true, false).size() == 1)
	app.session.pause()
	_button(app.session, "LevelList").pressed.emit()
	await process_frame
	_check("the pause menu leads back", app.session == null and app.level_select != null
			and not paused)
	app.ride(0)
	app.session.pause()
	(app.session.find_child("Ghost", true, false) as Button).button_pressed = false
	_button(app.session, "MainMenu").pressed.emit()
	await process_frame
	_check("and to the title", app.session == null and app.title_screen != null and not paused)
	_check("with the settings saved", not GameSettings.new(_settings_path()).ghost)
	app.show_levels()
	cards = _level_cards(app.level_select)
	_check("the next level is open now", not (cards[1] as LevelCard).disabled)
	app.ride(app.catalog.levels.size() - 1)
	app.session.course.update_progress(app.session.level.finish_x)
	_check("the last level offers no next", _button(app.session, "Primary").text == "Ride again")
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


func _test_skip_is_offered_after_ten_crashes() -> bool:
	var app: App = _start_app()
	app.ride(0)
	for i: int in PlayerProgress.SKIP_AFTER:
		_check("no offer before crash %d" % (i + 1), not _button(app.session, "Skip").visible)
		app.session.bike.crash()
		if i < PlayerProgress.SKIP_AFTER - 1:
			app.session.retry()
	_check("offered after ten", _button(app.session, "Skip").visible)
	_button(app.session, "Skip").pressed.emit()
	await process_frame
	_check("skipping opens the next level", app.session.level.id == &"long_shadow")
	app.ride(0)
	app.session.bike.crash()
	_check("not offered again once skipped", not _button(app.session, "Skip").visible)
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


func _test_level_list_fits_screens() -> bool:
	var screens: Dictionary[Vector2i, Vector4] = {
		Vector2i(1280, 720): Vector4.ZERO, Vector2i(1280, 960): Vector4.ZERO,
		Vector2i(1560, 720): Vector4(108, 0, 108, 39)}
	for size: Vector2i in screens:
		var viewport := SubViewport.new()
		viewport.size = size
		_world.add_child(viewport)
		var app: App = _start_app(viewport)
		var margins: Vector4 = screens[size]
		(app.find_child("SafeArea", true, false) as SafeArea).apply(margins)
		await process_frame
		await process_frame
		var safe := Rect2(margins.x, margins.y, size.x - margins.x - margins.z,
				size.y - margins.y - margins.w)
		_check_layout(app.level_select, safe, "level list at %s" % size)
		app.level_select.show_page(LevelSelect.Page.FIRE)
		await process_frame
		await process_frame
		_check_layout(app.level_select, safe, "fire chapter at %s" % size)
		_check("chapter text fits at %s" % size,
				(app.find_child("Chapter", true, false) as ChapterPicture).text_fits())
		app.level_select.show_page(LevelSelect.Page.WINTER)
		await process_frame
		await process_frame
		_check_layout(app.level_select, safe, "winter chapter at %s" % size)
		_check("winter text fits at %s" % size,
				(app.find_child("WinterChapter", true, false) as ChapterPicture).text_fits())
		var page: GoalsPage = app.find_child("GoalsPage", true, false)
		page.show()
		await process_frame
		await process_frame
		_check_layout(page, safe, "goals at %s" % size)
		for node: Node in page.find_children("*", "GoalCard", true, false):
			if not (node as GoalCard).text_fits() or not safe.encloses((node as GoalCard).get_global_rect()):
				_check("goal %d fits at %s" % [node.get_index() + 1, size], false)
		page.hide()
		for node: Node in _level_cards(app.level_select):
			var card := node as LevelCard
			if not card.text_fits():
				_check("text fits on card %s at %s" % [card.get_index() + 1, size], false)
		# The widest and tallest results, with every button showing.
		app.ride(0)
		(app.find_child("SafeArea", true, false) as SafeArea).apply(margins)
		app.session.elapsed = app.session.level.bronze_time
		app.session.course.update_progress(app.session.level.finish_x)
		for i: int in 15:
			await process_frame
		_check_layout(app.session, safe, "finish panel at %s" % size)
		viewport.queue_free()
		await process_frame
	DirAccess.remove_absolute(_progress_path())
	return true


## The crash panel does not pause, so the clock has to stop by itself.
func _test_clock_ignores_time_away() -> bool:
	var session: GameSession = _start_session("proving_ground")
	Input.action_press(&"ride_accelerate")
	await _seconds(0.3)
	Input.action_release(&"ride_accelerate")
	session.course.update_progress(session.level.checkpoints[0])
	session.bike.crash()
	var crashed_at: float = session.elapsed
	await _seconds(0.3)
	_check("time on the crash panel counts", session.elapsed > crashed_at + 0.2)
	session.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	var left_at: float = session.elapsed
	await _seconds(0.5)
	_check("time in another app does not", session.elapsed == left_at and not paused)
	session.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	await _seconds(0.3)
	_check("the clock goes on after coming back", session.elapsed > left_at + 0.2)
	session.restart()
	session.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	Input.action_press(&"ride_accelerate")
	await _seconds(0.3)
	Input.action_release(&"ride_accelerate")
	_check("riding starts the clock even without a focus event", session.elapsed > 0.2)
	return true


func _test_credits_show_every_license() -> bool:
	var app: App = _start_app()
	await process_frame
	var credits: Credits = app.find_child("Credits", true, false)
	_check("closed at first", not credits.visible)
	(app.find_child("OpenGoals", true, false) as Button).pressed.emit()
	(app.find_child("OpenCredits", true, false) as Button).pressed.emit()
	_check("opens", credits.visible)
	var list: Node = credits.find_child("List", true, false)
	var last: String = Engine.get_license_info().values().back().split("\n\n", false)[-1].strip_edges()
	var text: String = ""
	for i: int in 2000:
		await process_frame
		if (list.get_child(-1) as Label).text == last:
			break
	for label: Node in list.get_children():
		text += (label as Label).text + "\n"
	_check("reaches the end", text.ends_with(last + "\n"))
	_check("names the typeface license", "SIL OPEN FONT LICENSE Version 1.1" in text)
	_check("names the engine license", "Godot Engine contributors" in text)
	_send_key(KEY_ESCAPE, true)
	_send_key(KEY_ESCAPE, false)
	await process_frame
	await process_frame
	_check("Esc closes", not credits.visible)
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


func _test_release_settings_agree() -> bool:
	var preset := ConfigFile.new()
	_check("preset is readable", preset.load("res://export_presets.cfg") == OK)
	_check("versions match", preset.get_value("preset.0.options", "application/short_version")
			== ProjectSettings.get_setting("application/config/version"))
	_check("the font license ships", "OFL.txt" in String(preset.get_value("preset.0", "include_filter")))
	var icon := Image.load_from_file("res://assets/ui/app_icon.png")
	_check("icon is 1024 px without transparency", icon.get_size() == Vector2i(1024, 1024)
			and icon.detect_alpha() == Image.ALPHA_NONE and icon.get_format() == Image.FORMAT_RGB8)
	return true


func _test_lean_stops_after_release() -> bool:
	var bike: Motorcycle = _spawn(Vector2(0, -20000))
	await _seconds(0.3)
	bike.set_controls(0.0, 0.0, -1.0)
	await _seconds(0.25)
	var start: float = bike.chassis.rotation
	_check("the hold turned the bike", bike.chassis.angular_velocity < -1.5)
	bike.set_controls(0.0, 0.0, 0.0)
	await _seconds(0.8)
	_check_range("drift after letting go, deg",
			absf(rad_to_deg(wrapf(bike.chassis.rotation - start, -PI, PI))), 0.0, 50.0)
	_check_range("spin left", absf(bike.chassis.angular_velocity), 0.0, 0.3)
	return true


func _test_wheelie_does_not_loop_out() -> bool:
	var bike: Motorcycle = _spawn_on_flat()
	await _seconds(0.5)
	bike.set_controls(1.0, 0.0, 0.0)
	await _seconds(0.5)
	bike.set_controls(1.0, 0.0, -1.0)
	var highest: float = 0.0
	for i: int in 3 * TICKS:
		await physics_frame
		highest = maxf(highest, rad_to_deg(bike.nose_up()))
	_check_range("highest nose, deg", highest, 20.0, 60.0)
	_check("no crash", not bike.is_crashed)
	return true


## The levels rely on this: holding only the gas must not balance the bike.
func _test_gas_alone_gets_no_balance() -> bool:
	var bike: Motorcycle = _spawn(Vector2(0, -20000))
	await _seconds(0.3)
	bike.chassis.angular_velocity = -3.0
	bike.set_controls(1.0, 0.0, 0.0)
	await _seconds(0.5)
	_check("the rotation goes on", bike.chassis.angular_velocity < -2.0)
	return true


func _test_backflip_scores_in_a_real_jump() -> bool:
	var session: GameSession = _start_session("open_air")
	await _seconds(0.5)
	session.rider = Flipper.new(session)
	var titles: PackedStringArray = []
	session.tricks.trick_landed.connect(
			func(title: String, _points: int) -> void: titles.append(title))
	var ticks: int = 0
	while (ticks < 25 * TICKS and not session.bike.is_crashed
			and session.bike.chassis.global_position.x < 14000.0):
		await physics_frame
		ticks += 1
	_check("landed the flip %s" % titles, not session.bike.is_crashed
			and titles.size() > 0 and "Backflip" in " ".join(titles))
	_check("the score counts it", session.tricks.score >= TrickTracker.FLIP_POINTS)
	session.restart()
	_check("a restart clears the score", session.tricks.score == 0)
	return true


func _test_tricks_need_a_survived_landing() -> bool:
	var session: GameSession = _start_session("proving_ground")
	await _seconds(0.5)
	var tricks: TrickTracker = session.tricks
	tricks._add("Backflip", 500)
	session.bike.crash()
	await _seconds(0.6)
	_check("a crash earns nothing", tricks.score == 0)
	session.course.update_progress(session.level.checkpoints[0])
	session.retry()
	await _seconds(0.5)
	tricks._add("Backflip", 500)
	await _seconds(0.5)
	_check("a safe landing does", tricks.score == 500)
	tricks._add("Backflip", 500)
	await _seconds(0.5)
	_check("the next one in the chain counts double", tricks.score == 1500)
	session.retry()
	_check("points since the checkpoint are lost", tricks.score == 0)
	return true


func _test_ghost_file_is_safe() -> bool:
	var path: String = _ghost_folder().path_join("a.ghost")
	var track := GhostTrack.new()
	var bike: Motorcycle = _spawn(Vector2(100, -5000))
	for i: int in 240:
		await physics_frame
		track.record((i + 1) / 240.0, bike)
	_check("unfinished rides are not complete", not track.is_complete())
	track.finish_time = 1.0
	_check_range("samples per second", track.sample_count(), 30.0, 32.0)
	track.save(path)
	var copy: GhostTrack = GhostTrack.load_from(path)
	_check("comes back the same", copy != null and copy.at(0.51) == track.at(0.51)
			and is_equal_approx(copy.finish_time, 1.0))
	_check("no temporary file is left", not FileAccess.file_exists(path + ".new"))
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
	for damaged: PackedByteArray in [bytes.slice(0, 40), PackedByteArray([1, 2, 3]),
			PackedByteArray()]:
		var file := FileAccess.open(path, FileAccess.WRITE)
		file.store_buffer(damaged)
		file.close()
		_check("a damaged file of %d bytes is ignored" % damaged.size(),
				GhostTrack.load_from(path) == null)
	_check("a missing file is ignored", GhostTrack.load_from(path + "x") == null)
	_clear_ghosts()
	return true


func _test_ghost_follows_the_best_ride() -> bool:
	var app: App = _start_app()
	app.ride(0)
	_check("no ghost at first", app.session.rival == null)
	await _ride_to(app.session, 3000.0)
	var first: float = app.session.elapsed
	app.session.course.update_progress(app.session.level.finish_x)
	_check("the ride is kept", app.session.rival != null
			and is_equal_approx(app.session.rival.finish_time, first))
	app.session.restart()
	app.session.rider = PlayerInput.new()
	await _seconds(0.3)
	var ghost: GhostRider = app.session.get_node("GhostRider")
	_check("the ghost waits for the start", not ghost.visible)
	await _ride_to(app.session, 1500.0)
	await process_frame
	_check("then it rides along", ghost.visible)
	_check_range("the same ride keeps the ghost beside the bike", absf(
			app.session.rival.at(app.session.elapsed)[0]
			- app.session.bike.chassis.global_position.x), 0.0, 60.0)
	app.session.settings.change(&"ghost", false)
	await process_frame
	_check("the setting hides it", not ghost.visible)
	app.session.settings.change(&"ghost", true)
	await _seconds(2.0)
	app.session.elapsed = first + 5.0
	app.session.course.update_progress(app.session.level.finish_x)
	_check("a slower ride does not replace it",
			is_equal_approx(app.session.rival.finish_time, first))
	app.ride(0)
	_check("it is loaded next time", app.session.rival != null
			and is_equal_approx(app.session.rival.finish_time, first))
	app.free()
	DirAccess.remove_absolute(_progress_path())
	_clear_ghosts()
	return true


func _ride_to(session: GameSession, x: float) -> void:
	var pilot := Autopilot.new(session)
	pilot.plan = PLANS[String(session.level.id)]
	session.rider = pilot
	var ticks: int = 0
	while ticks < 20 * TICKS and session.bike.chassis.global_position.x < x:
		await physics_frame
		ticks += 1


func _test_birds_fly_from_the_bike() -> bool:
	var catalog: LevelCatalog = load("res://levels/catalog.tres")
	for level: LevelData in catalog.levels:
		var probe: GameSession = _start_session(level.id)
		var flock: GroundBirds = probe.get_node("GroundBirds")
		_check("%s has birds: %d" % [level.id, flock.count()], flock.count() >= 3)
		probe.free()
	var session: GameSession = _start_session("first_light")
	var birds: GroundBirds = session.get_node("GroundBirds")
	await _seconds(0.5)
	_check("they feed until the bike comes", birds.flying_count() == 0)
	await _ride_to(session, 4000.0)
	_check("then they fly", birds.flying_count() >= 3)
	_check("birds farther on still feed", birds.flying_count() < birds.count())
	session.restart()
	_check("they are back after a restart", birds.flying_count() == 0)
	return true


func _test_daily_track_depends_on_the_day() -> bool:
	var first: LevelData = DailyCourse.build("2027-03-01")
	_check("the same day gives the same track", first.points == DailyCourse.build("2027-03-01").points)
	_check("another day gives another", first.points != DailyCourse.build("2027-03-02").points)
	for day: int in range(1, 29):
		var level: LevelData = DailyCourse.build("2027-02-%02d" % day)
		var fine: bool = level.checkpoints.size() > 18 and level.finish_x >= DailyCourse.LENGTH
		for i: int in range(1, level.points.size()):
			fine = fine and level.points[i].x > level.points[i - 1].x
		for i: int in range(1, level.zones.size()):
			fine = fine and level.zones[i].start_x >= level.zones[i - 1].start_x
		for gate: float in level.checkpoints:
			fine = fine and not level.surface_at(gate).is_deadly
		if not fine:
			_check("day %d is well formed" % day, false)
	return true


func _start_run(day: String = "2027-03-01") -> GameSession:
	var session: GameSession = load("res://scenes/main.tscn").instantiate()
	session.level = DailyCourse.build(day)
	session.daylight = Daylight.new()
	session.settings_path = _settings_path()
	_world.add_child(session)
	return session


func _test_daylight_limits_the_ride() -> bool:
	var session: GameSession = _start_run()
	await _seconds(1.0)
	_check("the light waits for the start", session.daylight.left == Daylight.START)
	var pilot := Autopilot.new(session)
	session.rider = pilot
	await _seconds(2.0)
	_check_range("light after two seconds", session.daylight.left,
			Daylight.START - 2.1, Daylight.START - 1.9)
	_check("distance counts", session.metres() > 3)
	var before: float = session.daylight.left
	session.course.update_progress(session.level.checkpoints[0])
	_check("a gate brings light", session.daylight.left > before + 1.0)
	_check("there is no way back to a gate", not session.can_return())
	session.daylight.left = 5.0
	session.tricks.trick_landed.emit("Backflip", 500)
	_check_range("a flip brings light", session.daylight.left, 6.9, 7.1)
	session.daylight.left = 0.05
	await _seconds(0.2)
	_check("the ride ends in the dark", session.is_finished and not session.bike.is_crashed)
	_check("the panel shows the distance", (session.find_child("PanelTitle", true, false)
			as Label).text == "%d m" % session.metres())
	session.retry()
	_check("a new ride starts over", not session.is_finished and session.metres() == 0
			and session.daylight.left == Daylight.START)
	session.rider = PlayerInput.new()
	await _seconds(0.3)
	session.bike.crash()
	_check("a crash ends it too", session.is_finished)
	return true


func _test_last_light_is_recorded() -> bool:
	var app: App = _start_app()
	await process_frame
	(app.find_child("LastLight", true, false) as Button).pressed.emit()
	_check("one tap starts it", app.session != null and app.session.daylight != null)
	_check("no ghost on the first ride", app.session.rival == null)
	await _seconds(0.3)
	var pilot := Autopilot.new(app.session)
	app.session.rider = pilot
	await _seconds(4.0)
	app.session.daylight.left = 0.0
	await _seconds(0.1)
	var reached: int = app.session.metres()
	var today: String = DailyCourse.today()
	_check("the distance is saved: %d m" % reached, reached > 5
			and app.progress.best_run(today) == reached and app.progress.best_run() == reached)
	_check("the ride becomes the ghost", app.session.rival != null)
	app.ride_last_light()
	_check("it is there next time", app.session.rival != null)
	app.session.daylight.left = 0.0
	Input.action_press(&"ride_accelerate")
	await _seconds(0.2)
	Input.action_release(&"ride_accelerate")
	_check("a shorter ride changes nothing", app.session.is_finished
			and app.progress.best_run(today) == reached)
	app.progress.record_run("2001-01-01", 2)
	_check("another day starts from zero", app.progress.best_run(today) == 0
			and app.progress.best_run() == reached)
	app.ride_last_light()
	_check("and drops the old ghost", app.session.rival == null)
	app.free()
	DirAccess.remove_absolute(_progress_path())
	_clear_ghosts()
	return true


func _test_sky_darkens_with_the_light() -> bool:
	_check("full light is day", FallingSky.at(0.0).top == FallingSky.SKIES[0].top)
	_check("no light is night", FallingSky.at(1.0).top.is_equal_approx(FallingSky.SKIES[3].top))
	var previous: float = INF
	for i: int in 21:
		var sky: SkyPalette = FallingSky.at(i / 20.0)
		if i > 0 and sky.top.get_luminance() > previous + 0.001:
			_check("the sky never gets lighter at %d" % i, false)
		previous = sky.top.get_luminance()
		if sky.ridges[2].get_luminance() < Terrain.GROUND.get_luminance() + 0.05:
			_check("the ground stands out at %d" % i, false)
	_check("the day palette itself is unchanged", FallingSky.SKIES[0].ridges[0]
			== (load("res://resources/skies/day.tres") as SkyPalette).ridges[0]
			and FallingSky.at(0.2).ridges[0] != FallingSky.SKIES[0].ridges[0])
	return true


func _test_garage_opens_with_medals() -> bool:
	var app: App = _start_app()
	await process_frame
	app.show_garage()
	var cards: Array[Node] = app.garage_screen.find_children("*", "GarageCard", true, false)
	_check("one card for every bike, paint, and outfit", cards.size()
			== app.garage.models.size() + app.garage.paints.size() + app.garage.gears.size())
	_check("only the first of each is open", cards.filter(func(card: Node) -> bool:
			return not (card as Button).disabled).size() == 3)
	var total: int = (app.catalog.levels.size() * LevelData.Medal.GOLD
			+ app.goals.goals.size() + app.rivals.rivals.size() * app.rivals.reward)
	for card: Node in cards:
		_check("%s can be earned" % card.name, int((card as GarageCard).item.get("needed")) <= total)
	for level: LevelData in app.catalog.levels.slice(0, 4):
		app.progress.record_finish(level.id, level.gold_time, true)
	_check("gold medals count three", app.catalog.medal_points(app.progress) == 12)
	app.show_garage()
	(app.garage_screen.find_child("Hopper", true, false) as Button).pressed.emit()
	(app.garage_screen.find_child("Cobalt", true, false) as Button).pressed.emit()
	_check("the bike on show changes", app.garage_screen.bike.tuning == app.garage.models[1].tuning)
	await _seconds(1.5)
	_check("it settles and stands", not app.garage_screen.bike.is_crashed
			and app.garage_screen.bike.rear_wheel.is_grounded)
	(app.garage_screen.find_child("Back", true, false) as Button).pressed.emit()
	_check("back leads to the levels", app.level_select != null and app.garage_screen == null)
	app.progress = PlayerProgress.new(_progress_path())
	app.ride(0)
	_check("the choice is saved and ridden", app.session.bike.tuning == app.garage.models[1].tuning
			and app.session.paint.id == &"cobalt")
	app.progress.choose(GarageCatalog.MODEL, &"no such bike")
	_check("an unknown choice falls back", app.garage.model_for(app.progress).id == &"trail")
	_check("new medals name what they open",
			app.garage.opened_between(9, 13) == PackedStringArray(["Hopper", "Crimson"]))
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


## Two rides with the same controls must end in the same place, whatever is worn.
func _test_outfits_change_only_the_looks() -> bool:
	var app: App = _start_app()
	await process_frame
	var ends: PackedVector2Array = []
	# The first ride in a fresh app starts at another moment within a frame, so it
	# is ridden once before and not compared.
	for i: int in [0, 0, 3, 6]:
		var gear: RiderGear = app.garage.gears[i]
		app.progress.choose(GarageCatalog.GEAR, gear.id)
		app.ride(0)
		_check("%s is worn" % gear.title, (app.session.bike.find_child(
				"Visual", true, false) as BikeVisual).gear == gear)
		app.session.rider = FullGas.new()
		await _seconds(3.0)
		ends.append(app.session.bike.chassis.global_position)
	_check("the same ride %s" % ends, ends[1].distance_to(ends[2]) < 0.1
			and ends[1].distance_to(ends[3]) < 0.1)
	app.progress.choose(GarageCatalog.GEAR, &"no such outfit")
	_check("an unknown outfit falls back", app.garage.gear_for(app.progress).id == &"rider")
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


## Riding, standing, and thrown. A shape that cannot be drawn logs an error, and
## any error fails a test.
func _test_every_outfit_draws() -> bool:
	var garage: GarageCatalog = load("res://resources/bike/garage.tres")
	_add_flat_ground()
	for gear: RiderGear in garage.gears:
		var bike: Motorcycle = _bike_scene.instantiate()
		bike.wear(garage.models[0], garage.paints[0], gear)
		bike.position = Vector2(0, -90)
		_world.add_child(bike)
		await _seconds(0.13)
		bike.set_controls(1.0, 0.0, -1.0)
		await _seconds(0.42)
		bike.crash()
		await _seconds(0.25)
		_check("%s rides and falls" % gear.title, bike.ragdoll != null)
		bike.free()
	var kinds: Array = garage.gears.map(func(gear: RiderGear) -> int: return gear.helmet)
	for kind: int in RiderGear.Helmet.values():
		_check("helmet %d is used once" % kind, kinds.count(kind) == 1)
	return true


func _test_rivals_wear_their_own() -> bool:
	var list: RivalList = load("res://resources/rivals.tres")
	var worn: Array[RiderGear] = []
	for rival: Rival in list.rivals:
		_check("%s has an outfit nobody else has" % rival.title,
				rival.gear != null and rival.gear not in worn)
		worn.append(rival.gear)
	return true


func _test_garage_fits_screens() -> bool:
	var screens: Dictionary[Vector2i, Vector4] = {
		Vector2i(1280, 720): Vector4.ZERO, Vector2i(1280, 960): Vector4.ZERO,
		Vector2i(1560, 720): Vector4(108, 0, 108, 39)}
	for size: Vector2i in screens:
		var viewport := SubViewport.new()
		viewport.size = size
		_world.add_child(viewport)
		var app: App = _start_app(viewport)
		app.show_garage()
		var margins: Vector4 = screens[size]
		(app.garage_screen.find_child("SafeArea", true, false) as SafeArea).apply(margins)
		await process_frame
		await process_frame
		for kind: String in [GarageCatalog.MODEL, GarageCatalog.PAINT, GarageCatalog.GEAR]:
			app.garage_screen.show_kind(kind)
			await process_frame
			await process_frame
			_check_layout(app.garage_screen, Rect2(margins.x, margins.y,
					size.x - margins.x - margins.z, size.y - margins.y - margins.w),
					"garage, %s at %s" % [kind, size])
		viewport.queue_free()
		await process_frame
	DirAccess.remove_absolute(_progress_path())
	return true


func _test_hopper_rides_early_levels() -> bool:
	return await _bike_rides_levels(1, 0, 5)


func _test_hopper_rides_late_levels() -> bool:
	return await _bike_rides_levels(1, 5, 10)


func _test_hauler_rides_early_levels() -> bool:
	return await _bike_rides_levels(2, 0, 5)


func _test_hauler_rides_late_levels() -> bool:
	return await _bike_rides_levels(2, 5, 10)


func _test_hopper_rides_fire_levels() -> bool:
	return await _bike_rides_levels(1, 10, 15)


func _test_hauler_rides_fire_levels() -> bool:
	return await _bike_rides_levels(2, 10, 15)


## Every stretch between checkpoints must be possible on every bike. The speeds
## were planned for the first bike, so others may try faster or slower.
func _bike_rides_levels(bike: int, first: int, end: int) -> bool:
	var catalog: LevelCatalog = load("res://levels/catalog.tres")
	var garage: GarageCatalog = load("res://resources/bike/garage.tres")
	for level: LevelData in catalog.levels.slice(first, end):
		var session: GameSession = load("res://scenes/main.tscn").instantiate()
		session.level = level
		session.model = garage.models[bike]
		session.paint = garage.paints[0]
		session.settings_path = _settings_path()
		_world.add_child(session)
		var tries: int = 0
		while not session.is_finished and tries < 14:
			var pilot := Autopilot.new(session)
			var plan: PackedVector2Array = []
			# Untyped on purpose: Godot 4.7.2 keeps the constant's lists as plain arrays
			# and reads garbage if a loop trusts their declared type.
			var plans: Dictionary = PLANS
			for step: Vector2 in plans[String(level.id)]:
				plan.append(Vector2(step.x, step.y * [1.0, 0.92, 1.08, 0.85, 1.16][tries % 5]))
			pilot.plan = plan
			session.rider = pilot
			var ticks: int = 0
			while ticks < 45 * TICKS and not session.is_finished and not session.bike.is_crashed:
				await physics_frame
				ticks += 1
			tries += 1
			if not session.is_finished:
				session.retry()
		_check("%s on %s, attempt %d" % [level.title, garage.models[bike].title, tries],
				session.is_finished)
		session.free()
	return true


func _test_slow_motion_ends() -> bool:
	var session: GameSession = _start_session("proving_ground")
	await _seconds(0.3)
	session.bike.crash()
	_check("a crash slows time", Engine.time_scale < 0.5)
	for i: int in 60:
		await process_frame
	_check("then it runs normally", is_equal_approx(Engine.time_scale, 1.0))
	session.restart()
	session.bike.crash()
	session.restart()
	_check("a restart does not wait for it", is_equal_approx(Engine.time_scale, 1.0))
	session.settings.change(&"camera_shake", false)
	session.bike.crash()
	_check("the setting turns it off", is_equal_approx(Engine.time_scale, 1.0))
	session.settings.change(&"camera_shake", true)
	session.restart()
	session.bike.crash()
	session.free()
	_check("leaving the ride restores time", is_equal_approx(Engine.time_scale, 1.0))
	return true


func _test_music_loops_and_can_be_off() -> bool:
	var app: App = _start_app()
	await process_frame
	var player: AudioStreamPlayer = app.get_node("Music")
	var bus: int = AudioServer.get_bus_index(&"Music")
	_check("it plays and loops", player.playing and player.bus == &"Music"
			and (player.stream as AudioStreamWAV).loop_mode == AudioStreamWAV.LOOP_FORWARD)
	app.ride(0)
	app.session.settings.change(&"music", false)
	_check("the setting mutes it", AudioServer.is_bus_mute(bus))
	app.session.settings.change(&"music", true)
	_check("and brings it back", not AudioServer.is_bus_mute(bus))
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


func _test_long_road_passes_through_the_night() -> bool:
	_check("starts by day", JourneySky.at(0.0).darkness() == 0.0 and JourneySky.at(0.0).moonlight == 0.0)
	var night: SkyPalette = JourneySky.at(0.65)
	_check("the moon and the stars are out", night.darkness() == 1.0
			and night.moonlight == 1.0 and night.stars == 1.0)
	_check("ends at dawn", JourneySky.at(1.0).darkness() == 0.0 and JourneySky.at(1.0).moonlight == 0.0)
	var jump: float = 0.0
	for i: int in 1000:
		jump = maxf(jump, absf(JourneySky.at(i / 1000.0).top.get_luminance()
				- JourneySky.at((i + 1) / 1000.0).top.get_luminance()))
	_check_range("largest step between two moments", jump, 0.0, 0.02)
	var before: float = 0.0
	for number: int in [1, 4, 9, 20]:
		var road: LevelData = DailyCourse.build_road(number)
		_check("road %d: %.0f px, %d gates" % [number, road.finish_x, road.checkpoints.size()],
				road.finish_x > before * 0.95 and road.finish_x >= DailyCourse.FIRST_ROAD
				and road.gold_time < road.silver_time and road.silver_time < road.bronze_time)
		before = road.finish_x
	_check("a road never changes",
			DailyCourse.build_road(2).points == DailyCourse.build_road(2).points)
	return true


## A careful rider must not get past any wall, ravine, or bridge.
func _test_slow_riders_fail_speed_pieces() -> bool:
	await _ride_speed_pieces(DailyCourse.build_road(4), func(_needed: float) -> float: return 390.0, false)
	return true


## A little more than the speed on the board is enough.
func _test_signs_tell_the_truth() -> bool:
	await _ride_speed_pieces(DailyCourse.build_road(4), func(needed: float) -> float: return needed + 15.0, true)
	return true


func _ride_speed_pieces(level: LevelData, choose_speed: Callable, should_pass: bool) -> void:
	var session: GameSession = load("res://scenes/main.tscn").instantiate()
	session.level = level
	root.add_child(session)
	for board: Vector2 in session.level.signs.slice(0, 6):
		session.restart()
		var from: float = board.x - 260.0
		session.bike.position = Vector2(from,
				session.terrain.height_at(from) - GameSession.SPAWN_CLEARANCE)
		var goal: float = board.x + 1700.0
		for vent: Vector2 in session.level.vents:
			if absf(vent.x - board.x - 780.0) < 10.0:
				goal = board.x + 2200.0
		for wind: Vector3 in session.level.winds:
			if absf(wind.x - board.x - 1050.0) < 10.0:
				goal = wind.x + wind.y + 200.0
		for air: Vector3 in session.level.hot_air:
			if absf(air.x - board.x - 1120.0) < 10.0:
				goal = air.x + air.y + 300.0
		for bridge: Vector3 in session.level.bridges:
			if absf(bridge.x - board.x - 700.0) < 100.0:
				goal = bridge.x + bridge.y + 200.0
		var pilot := Autopilot.new(session)
		pilot.target_speed = choose_speed.call(board.y)
		pilot.max_speed = pilot.target_speed + 30.0
		session.rider = pilot
		for i: int in 8 * TICKS:
			await physics_frame
			if session.bike.is_crashed or session.bike.chassis.global_position.x > goal:
				break
		var passed: bool = session.bike.chassis.global_position.x > goal
		_check("board %.0f at %.0f: passed %s" % [board.y, board.x, passed], passed == should_pass)
	session.free()


func _test_fire_levels_need_speed() -> bool:
	await _check_levels_need_speed(10, 15)
	return true


func _test_early_levels_need_speed() -> bool:
	await _check_levels_need_speed(0, 6)
	return true


func _test_late_levels_need_speed() -> bool:
	await _check_levels_need_speed(6, 10)
	return true


func _check_levels_need_speed(from: int, to: int) -> void:
	var catalog: LevelCatalog = load("res://levels/catalog.tres")
	for level: LevelData in catalog.levels.slice(from, to):
		_check("%s has speed pieces" % level.id, not level.signs.is_empty())
		await _ride_speed_pieces(level, func(_needed: float) -> float: return 380.0, false)
		await _ride_speed_pieces(level, func(needed: float) -> float: return needed + 40.0, true)


func _test_new_shape_keeps_the_medal() -> bool:
	var level := LevelData.new()
	level.id = &"trial"
	level.gold_time = 20.0
	level.silver_time = 25.0
	level.bronze_time = 30.0
	level.former_medal_times = Vector3(10, 12, 15)
	level.revision = 2
	var progress := PlayerProgress.new(_progress_path())
	progress.record_finish(level.id, 11.0, true)
	progress.follow_revision(level)
	_check("still finished", progress.is_finished(level.id) and progress.is_passed(level.id))
	_check("the silver medal stays", progress.medal(level) == LevelData.Medal.SILVER)
	_check("the old time is gone", progress.best_time(level.id) == 0.0)
	_check("any finish is the best now", progress.record_finish(level.id, 28.0, false)
			and progress.best_time(level.id) == 28.0)
	_check("a slow finish takes nothing away", progress.medal(level) == LevelData.Medal.SILVER)
	progress = PlayerProgress.new(_progress_path())
	progress.follow_revision(level)
	_check("it happens only once", progress.best_time(level.id) == 28.0)
	progress.record_finish(level.id, 19.0, false)
	_check("a better medal counts", progress.medal(level) == LevelData.Medal.GOLD)
	DirAccess.remove_absolute(_progress_path())
	return true


## Whoever balances must do better than whoever only holds the gas.
func _test_balancing_rider_survives_descents() -> bool:
	var crashes: int = 0
	var rides: int = 0
	for habit: HumanRider.Habit in HumanRider.Habit.values():
		for slope: float in [0.5, 0.85]:
			for speed: float in [500.0, 700.0, 900.0]:
				var session: GameSession = load("res://scenes/main.tscn").instantiate()
				session.level = _make_descent(slope)
				_world.add_child(session)
				session.bike.position.x += rides * 7.0
				var rider := HumanRider.new(session)
				rider.speed = speed
				rider.habit = habit
				session.rider = rider
				for i: int in 12 * TICKS:
					await physics_frame
					rider.advance()
					if session.bike.is_crashed or session.is_finished:
						break
				rides += 1
				crashes += int(session.bike.is_crashed)
				session.free()
	_check_range("crashes in %d descents" % rides, crashes, 0.0, 3.0)
	return true


func _make_descent(slope: float) -> LevelData:
	var zone := SurfaceZone.new()
	zone.start_x = -500.0
	zone.surface = load("res://resources/surfaces/rock.tres")
	var level := LevelData.new()
	level.zones = [zone]
	var at := Vector2(900, 0)
	var points: PackedVector2Array = [Vector2(-500, 0), at]
	for i: int in 4:
		for step: Vector2 in [Vector2(500, 500.0 * slope), Vector2(130, -36),
				Vector2(130, 36.0 + 130.0 * slope), Vector2(260, 0)]:
			at += step
			points.append(at)
	points.append(at + Vector2(3500, 0))
	level.points = points
	level.finish_x = at.x + 700.0
	return level


## Holding a lean that brings the bike back to level must not spin it past.
func _test_corrections_never_flip() -> bool:
	_add_flat_ground()
	for tilt: float in [-0.9, -0.5, 0.5, 0.9]:
		var bike: Motorcycle = _spawn(Vector2(0, -1500))
		await _seconds(0.1)
		for body: RigidBody2D in [bike.chassis, bike.rear_wheel, bike.front_wheel]:
			var place: Vector2 = body.global_position - bike.chassis.global_position
			PhysicsServer2D.body_set_state(body.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM,
					Transform2D(tilt, bike.chassis.global_position + place.rotated(tilt)))
		var most: float = 0.0
		for i: int in roundi(0.45 * TICKS):
			bike.set_controls(0.0, 0.0, -signf(tilt))
			await physics_frame
			most = maxf(most, absf(bike.chassis.angular_velocity))
		_check_range("spin while correcting %.1f" % tilt, most, 0.5, 8.0)
		bike.free()
	return true


func _test_vent_throws_the_same_way() -> bool:
	_add_flat_ground()
	var heights: PackedFloat32Array = []
	for speed: float in [300.0, 600.0, 900.0]:
		var bike: Motorcycle = _spawn(Vector2(-400, -84))
		var vent := Vent.new()
		vent.strength = 700.0
		_world.add_child(vent)
		await _seconds(0.4)
		for body: RigidBody2D in [bike.chassis, bike.rear_wheel, bike.front_wheel]:
			body.linear_velocity = Vector2(speed, 0)
		var highest: float = 0.0
		for i: int in 2 * TICKS:
			await physics_frame
			highest = minf(highest, bike.chassis.global_position.y)
		heights.append(-highest)
		_check("lands upright at %.0f" % speed, not bike.is_crashed)
		bike.free()
		vent.free()
	_check("heights %s" % heights, heights[0] > 220.0 and absf(heights[0] - heights[2]) < 40.0)
	return true


func _test_every_road_has_a_volcano() -> bool:
	for number: int in [1, 2, 3, 5, 8, 12, 20]:
		var level: LevelData = DailyCourse.build_road(number)
		var speeds: Array = []
		for vent: Vector2 in level.vents:
			speeds.append(vent.y)
		_check("road %d has both kinds of vent" % number,
				DailyCourse.SMALL_VENT in speeds and DailyCourse.BIG_VENT in speeds)
		var is_hot: bool = true
		for zone: SurfaceZone in level.zones:
			if zone.start_x >= level.volcano.x and zone.start_x < level.volcano.y:
				is_hot = is_hot and (zone.surface.is_hot or zone.surface.has_pebbles)
		_check("road %d has no water in it" % number, is_hot)
	return true


func _test_goals_count_and_open_paints() -> bool:
	var app: App = _start_app()
	await process_frame
	_check("nothing is reached at first", app.goals.reached(app.progress, app.catalog).is_empty()
			and app.points() == 0)
	app.ride(0)
	app.session.tricks.best_flips = 2
	app.session.tricks.trick_landed.emit("Double Backflip", 2000)
	_check("a double counts for two goals", app.goals.reached(app.progress, app.catalog).size() == 2
			and app.points() == 2)
	_check("it is announced", "Double" in (app.session.find_child("Toast", true, false) as Label).text)
	app.ride_road(1)
	app.session.finished.emit(100.0, true)
	_check("a clean road counts for two more", app.points() == 4)
	_check("the paint it opens is named", "Cobalt" in (
			app.session.find_child("PanelDetail", true, false) as Label).text)
	app.progress = PlayerProgress.new(_progress_path())
	_check("goals are saved", app.points() == 4)
	app.progress.record_run("2001-01-01", 10000)
	for level: LevelData in app.catalog.levels:
		app.progress.record_finish(level.id, level.gold_time, true)
	for kind: String in ["flips", "chain", "wheelie", "style"]:
		app.progress.record_feat(kind, 5000)
	_check("all goals can be reached", app.goals.reached(app.progress, app.catalog).size()
			== app.goals.goals.size())
	_check("and open everything", app.garage.opened_between(app.points(), 999).is_empty())
	app.free()
	DirAccess.remove_absolute(_progress_path())
	_clear_ghosts()
	return true


func _test_tips_stop_after_a_finish() -> bool:
	var app: App = _start_app()
	await process_frame
	app.ride(0)
	_check("tips on the first ride", app.session.teaches)
	app.ride(1)
	app.session.bike.position.x = app.session.level.tip_places[1] + 100.0
	await _seconds(0.2)
	_check("the tip shows", (app.session.find_child("Toast", true, false) as Label).text
			== app.session.level.tip_texts[1])
	for level: LevelData in app.catalog.levels:
		_check("%s has a text for each place" % level.id,
				level.tip_places.size() == level.tip_texts.size()
				and level.tip_controls.size() <= level.tip_texts.size())
	app.progress.record_finish(&"first_light", 20.0, true)
	app.ride(0)
	_check("none after a finish", not app.session.teaches)
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


## Levels must ask for speed and balance, never for the exact timing of a machine.
func _test_clumsy_rider_finishes_early_levels() -> bool:
	return await _ride_clumsily(0, 5)


func _test_clumsy_rider_finishes_late_levels() -> bool:
	return await _ride_clumsily(5, 10)


func _test_clumsy_rider_finishes_fire_levels() -> bool:
	return await _ride_clumsily(10, 15)


func _ride_clumsily(first: int, end: int) -> bool:
	var catalog: LevelCatalog = load("res://levels/catalog.tres")
	for level: LevelData in catalog.levels.slice(first, end):
		var session: GameSession = _start_session(String(level.id))
		var crashes: int = 0
		var stage: int = 0
		var tries: int = 0
		var most: int = 0
		var rider: HumanRider = null
		for i: int in 200 * TICKS:
			if rider == null:
				rider = HumanRider.new(session)
				# Like a person, it tries another speed after a crash.
				rider.speed = [700.0, 850.0, 950.0, 600.0, 780.0, 520.0][tries % 6]
				session.rider = rider
			await physics_frame
			rider.advance()
			var gate: float = session.course.respawn_x()
			if session.course.has_checkpoint() and level.checkpoints.find(gate) + 1 > stage:
				stage = level.checkpoints.find(gate) + 1
				tries = 0
				rider = null
			if session.is_finished or tries > 9:
				break
			if session.bike.is_crashed or session.is_stalled():
				crashes += 1
				tries += 1
				most = maxi(most, tries)
				session.retry()
				rider = null
		_check("%s: %d crashes, at most %d in one place" % [level.id, crashes, most],
				session.is_finished)
		session.free()
	return true


## A recording is only good for the track it was made on.
func _test_rival_rides_fit_their_tracks() -> bool:
	var list: RivalList = load("res://resources/rivals.tres")
	var garage: GarageCatalog = load("res://resources/bike/garage.tres")
	var pace: float = 0.0
	for rival: Rival in list.rivals:
		var level: LevelData = DailyCourse.build_duel(rival)
		var ride: GhostTrack = rival.load_ride()
		_check("%s has a ride" % rival.title, ride != null)
		if ride == null:
			continue
		var terrain := Terrain.new()
		_world.add_child(terrain)
		terrain.build(level)
		var deepest: float = 0.0
		var farthest_jump: float = 0.0
		var before: PackedFloat32Array = ride.at(0.0)
		for i: int in ride.sample_count():
			var now: PackedFloat32Array = ride.at(i / GhostTrack.RATE)
			for axle: int in [3, 5]:
				var x: float = now[axle]
				# Beside a cliff the ground jumps, so the highest place nearby counts.
				var ground: float = maxf(terrain.height_at(x),
						maxf(terrain.height_at(x - 30.0), terrain.height_at(x + 30.0)))
				deepest = maxf(deepest, now[axle + 1] - ground)
			farthest_jump = maxf(farthest_jump, absf(now[0] - before[0]))
			before = now
		_check_range("%s: wheels below the ground" % rival.title, deepest, 0.0, 6.0)
		_check_range("%s: longest step" % rival.title, farthest_jump, 0.0, 60.0)
		_check("%s crosses the finish on time" % rival.title,
				absf(ride.time_at(level.finish_x) - ride.finish_time) < 0.1)
		var speed: float = (level.finish_x - level.start_x) / ride.finish_time
		_check("%s is faster than the one before: %.0f px/s" % [rival.title, speed], speed > pace)
		pace = speed
		_check("%s rides a bike from the garage" % rival.title,
				garage.model_named(rival.bike).id == rival.bike)
		terrain.free()
	return true


func _test_rivals_open_one_by_one() -> bool:
	var app: App = _start_app()
	await process_frame
	var list: RivalList = app.rivals
	_check("nobody is there at first", list.next_to_meet(app.progress,
			app.catalog.passed_count(app.progress)) == -1)
	for i: int in 2:
		app.progress.record_finish(app.catalog.levels[i].id, 90.0, true)
	app.ride(2)
	app.session.elapsed = 90.0
	app.session.course.update_progress(app.session.level.finish_x)
	_check("the third level announces the first rival",
			"Mira" in (app.find_child("PanelDetail", true, false) as Label).text)
	var passed: int = app.catalog.passed_count(app.progress)
	_check("only the first is open", list.is_open(0, app.progress, passed)
			and not list.is_open(1, app.progress, passed))
	for i: int in list.patience - 1:
		app.progress.record_duel(&"duel_mira", false)
	_check("four losses open nothing", not list.is_open(1, app.progress, passed))
	app.progress.record_duel(&"duel_mira", false)
	_check("five do", list.is_open(1, app.progress, passed))
	_check("losses are worth nothing", list.points(app.progress) == 0)
	app.progress.record_duel(&"duel_mira", true)
	app.progress = PlayerProgress.new(_progress_path())
	_check("a win is saved and worth points", app.progress.has_won(&"duel_mira")
			and list.points(app.progress) == list.reward)
	app.show_levels()
	(app.find_child("ToDuels", true, false) as Button).pressed.emit()
	var cards: Array[Node] = app.find_children("*", "DuelCard", true, false)
	_check("one card for each rival", cards.size() == list.rivals.size()
			and (cards[0] as Control).is_visible_in_tree())
	(cards[1] as Button).pressed.emit()
	_check("a card starts the duel", app.session.opponent == list.rivals[1])
	app.show_levels()
	_check("the list comes back to the duels",
			(app.find_child("DuelGrid", true, false) as Control).visible)
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


func _test_duel_is_won_and_lost() -> bool:
	var app: App = _start_app()
	await process_frame
	for i: int in 3:
		app.progress.record_finish(app.catalog.levels[i].id, 90.0, true)
	app.ride_duel(0)
	var session: GameSession = app.session
	var rival: RivalRider = session.get_node("RivalRider")
	var start: Vector2 = Vector2(session.opponent_ride.at(0.0)[0], 0.0)
	await _seconds(1.0)
	_check("the rival waits for the player", absf(rival.place().x - start.x) < 1.0 and rival.visible)
	var pilot := Autopilot.new(session)
	session.rider = pilot
	await _seconds(3.0)
	_check("and rides with them", rival.place().x > start.x + 300.0)
	var drawn: Array[int] = [0]
	rival.draw.connect(func() -> void: drawn[0] += 1)
	for i: int in 30:
		await process_frame
	_check_range("drawings in 30 frames", drawn[0], 20, 31)
	var before: float = rival.place().x
	session.pause()
	# Between frames, as when a player taps. Resuming inside a physics tick after
	# pausing between frames makes Godot 4.7.2 log errors about its body lists.
	await create_timer(0.3).timeout
	_check("a pause stops both", rival.place().x == before)
	session.resume()
	await _seconds(0.1)
	session.bike.crash()
	await _seconds(0.5)
	_check("a crash does not stop the rival", rival.place().x > before)
	var finish: float = session.level.finish_x
	session.elapsed = session.opponent_ride.finish_time - 1.5
	session.course.update_progress(finish)
	_check("a win is kept", app.progress.has_won(&"duel_mira") and session.is_finished)
	_check("the way on leads to the next rival",
			"Otto" in (app.find_child("Primary", true, false) as Button).text)
	_check("the rival says something", session.opponent.after_losing
			in (app.find_child("PanelDetail", true, false) as Label).text)
	app._ride_next()
	session = app.session
	session.elapsed = session.opponent_ride.finish_time
	session.course.update_progress(session.level.finish_x)
	_check("a tie is not a win", not app.progress.has_won(&"duel_otto")
			and app.progress.losses(&"duel_otto") == 1)
	_check("a duel leaves no ghost file", not FileAccess.file_exists(
			_ghost_folder().path_join("duel_otto.ghost")))
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


## The first two rivals are for everyone, retries included.
func _test_clumsy_rider_beats_the_first_rivals() -> bool:
	for i: int in 2:
		var seconds: float = await _time_of_duel(i, func(session: GameSession, tries: int) -> PlayerInput:
				var rider := HumanRider.new(session)
				rider.speed = [700.0, 850.0, 600.0, 780.0][tries % 4]
				return rider)
		_check("%.1f s is enough for rival %d" % [seconds, i + 1], seconds
				< (load("res://resources/rivals.tres") as RivalList).rivals[i].load_ride().finish_time)
	return true


## Nobody is out of reach: a rider without mistakes beats even the last ones.
func _test_fast_rider_beats_the_last_rivals() -> bool:
	for i: int in [4, 5]:
		var best: float = INF
		for speed: float in [860.0, 920.0]:
			best = minf(best, await _time_of_duel(i, func(session: GameSession, tries: int) -> PlayerInput:
					var rider := Autopilot.new(session)
					rider.target_speed = speed - 60.0 * tries
					rider.max_speed = rider.target_speed + 100.0
					return rider))
		_check("%.1f s is enough for rival %d" % [best, i + 1], best
				< (load("res://resources/rivals.tres") as RivalList).rivals[i].load_ride().finish_time)
	return true


## Rides one duel with a new rider after each gate and each crash.
func _time_of_duel(index: int, make_rider: Callable) -> float:
	var rival: Rival = (load("res://resources/rivals.tres") as RivalList).rivals[index]
	var session: GameSession = load("res://scenes/main.tscn").instantiate()
	session.level = DailyCourse.build_duel(rival)
	session.settings_path = _settings_path()
	_world.add_child(session)
	var tries: int = 0
	var gate: float = session.course.respawn_x()
	session.rider = make_rider.call(session, 0)
	for i: int in 200 * TICKS:
		await physics_frame
		if session.rider is HumanRider:
			(session.rider as HumanRider).advance()
		if session.course.respawn_x() != gate:
			gate = session.course.respawn_x()
			if tries > 0:
				tries = 0
				session.rider = make_rider.call(session, 0)
		if session.is_finished:
			break
		if session.bike.is_crashed or session.is_stalled():
			tries += 1
			session.retry()
			session.rider = make_rider.call(session, tries)
	var seconds: float = session.elapsed if session.is_finished else INF
	session.free()
	return seconds


func _test_duels_fit_screens() -> bool:
	var screens: Dictionary[Vector2i, Vector4] = {
		Vector2i(1280, 720): Vector4.ZERO, Vector2i(1280, 960): Vector4.ZERO,
		Vector2i(1560, 720): Vector4(108, 0, 108, 39)}
	for size: Vector2i in screens:
		var viewport := SubViewport.new()
		viewport.size = size
		_world.add_child(viewport)
		var app: App = _start_app(viewport)
		var margins: Vector4 = screens[size]
		var safe := Rect2(margins.x, margins.y, size.x - margins.x - margins.z,
				size.y - margins.y - margins.w)
		(app.find_child("SafeArea", true, false) as SafeArea).apply(margins)
		app.level_select.show_page(LevelSelect.Page.DUELS)
		await process_frame
		await process_frame
		_check_layout(app.level_select, safe, "duels at %s" % size)
		for card: Node in app.find_children("*", "DuelCard", true, false):
			if not (card as DuelCard).text_fits():
				_check("text fits on duel %d at %s" % [card.get_index() + 1, size], false)
		for i: int in app.rivals.rivals.size():
			app.ride_duel(i)
			(app.find_child("SafeArea", true, false) as SafeArea).apply(margins)
			await process_frame
			var bar: Rect2 = (app.find_child("DuelBar", true, false) as Control).get_global_rect()
			_check("the bar is clear of the numbers and buttons", safe.encloses(bar)
					and not bar.grow(20.0).intersects((app.find_child("Time", true, false) as Control).get_global_rect())
					and not bar.grow(20.0).intersects((app.find_child("Restart", true, false) as Control).get_global_rect()))
			app.session.elapsed = 100.0 if i % 2 else 10.0
			app.session.course.update_progress(app.session.level.finish_x)
			for k: int in 15:
				await process_frame
			_check_layout(app.session, safe, "end of duel %d at %s" % [i + 1, size])
		viewport.queue_free()
		await process_frame
	DirAccess.remove_absolute(_progress_path())
	return true


## However fast the bike comes, it lands on the next trampoline.
func _test_trampoline_throws_to_the_next() -> bool:
	_add_flat_ground()
	for speed: float in [120.0, 500.0, 950.0]:
		var bike: Motorcycle = _spawn(Vector2(-300, -84))
		var trampoline := Trampoline.new()
		trampoline.strength = 900.0
		trampoline.reach = 790.0
		_world.add_child(trampoline)
		await _seconds(0.4)
		for body: RigidBody2D in [bike.chassis, bike.rear_wheel, bike.front_wheel]:
			body.linear_velocity = Vector2(speed, 0)
		var highest: float = 0.0
		var ticks: int = 0
		while ticks < 6 * TICKS and not (highest < -300.0 and bike.air_time == 0.0):
			await physics_frame
			ticks += 1
			bike.set_controls(0.3 if highest > -300.0 else 0.0, 0.0, 0.0)
			trampoline.advance(bike, 1.0 / TICKS)
			highest = minf(highest, bike.chassis.global_position.y)
		_check_range("landing at %.0f px/s" % speed, bike.chassis.global_position.x,
				790.0 - Trampoline.WIDTH * 0.5, 790.0 + Trampoline.WIDTH * 0.5)
		# Without balance the bike tips back a little, but one flight is no crash.
		var tilt: float = bike.chassis.rotation
		await _seconds(0.5)
		_check("the landing holds after a tilt of %.2f" % tilt, not bike.is_crashed)
		bike.free()
		trampoline.free()
	return true


func _test_boost_pad_has_a_limit() -> bool:
	_add_flat_ground()
	for speed: float in [200.0, 960.0]:
		var bike: Motorcycle = _spawn(Vector2(-200, -84))
		var pad := BoostPad.new()
		pad.length = 420.0
		_world.add_child(pad)
		await _seconds(0.4)
		for body: RigidBody2D in [bike.chassis, bike.rear_wheel, bike.front_wheel]:
			body.linear_velocity = Vector2(speed, 0)
		var fastest: float = 0.0
		for i: int in 2 * TICKS:
			await physics_frame
			pad.advance(bike, 1.0 / TICKS)
			fastest = maxf(fastest, bike.chassis.linear_velocity.x)
		_check_range("speed after coming in at %.0f" % speed, fastest, 750.0,
				BoostPad.TOP_SPEED + 30.0)
		_check("upright", not bike.is_crashed)
		bike.free()
		pad.free()
	return true


## Cards of levels only. Park cards are built on the same class.
func _level_cards(parent: Node) -> Array[Node]:
	return parent.find_children("*", "LevelCard", true, false).filter(
			func(card: Node) -> bool: return card is not StuntCard)


func _start_park(index: int, rider: PlayerInput = null) -> GameSession:
	var session: GameSession = load("res://scenes/main.tscn").instantiate()
	session.park = (load("res://resources/stunts.tres") as StuntList).parks[index]
	session.level = StuntCourse.build_park(session.park)
	session.settings_path = _settings_path()
	_world.add_child(session)
	if rider:
		session.rider = rider
	return session


func _test_rings_need_a_safe_landing() -> bool:
	var session: GameSession = _start_park(0)
	await _seconds(0.5)
	var ring: AirRing = session.course.find_children("*", "AirRing", true, false)[0]
	ring.position = session.bike.chassis.global_position
	await _seconds(0.1)
	_check("the ring waits for the landing", session.tricks.score == 0
			and session.tricks.pending() == TrickTracker.RING_POINTS)
	await _seconds(0.5)
	_check("it counts once", session.tricks.score == TrickTracker.RING_POINTS)
	session.restart()
	await _seconds(0.1)
	_check("a restart brings it back", session.tricks.pending() == TrickTracker.RING_POINTS)
	session.bike.crash()
	await _seconds(0.6)
	_check("a crash takes it away", session.tricks.score == 0 and session.tricks.pending() == 0)
	return true


## Turning back to the same ramp must not beat a ride to the finish.
func _test_park_jump_counts_once() -> bool:
	var session: GameSession = _start_park(0)
	var tricks: TrickTracker = session.tricks
	_check("the first time", tricks.only_forward and tricks._is_new_ground(1000.0))
	_check("not again", not tricks._is_new_ground(1000.0) and not tricks._is_new_ground(600.0))
	tricks.save_checkpoint()
	_check("farther on, yes", tricks._is_new_ground(3000.0))
	tricks.return_to_checkpoint()
	_check("after a fall only what was lost", not tricks._is_new_ground(900.0)
			and tricks._is_new_ground(3000.0))
	tricks.reset()
	_check("a restart gives everything back", tricks._is_new_ground(1000.0))
	tricks.only_forward = false
	_check("levels do not care", tricks._is_new_ground(10.0) and tricks._is_new_ground(10.0))
	return true


func _test_stunt_medals_first_parks() -> bool:
	return await _ride_parks(0, 2)


func _test_stunt_medals_middle_parks() -> bool:
	return await _ride_parks(2, 4)


func _test_stunt_medals_moonlight() -> bool:
	return await _ride_parks(4, 5)


func _test_stunt_medals_summit() -> bool:
	return await _ride_parks(5, 6)


## Holding the gas earns nothing, a clumsy rider arrives, one more flip in each
## jump is worth the next medal.
func _ride_parks(first: int, end: int) -> bool:
	for i: int in range(first, end):
		for who: String in ["gas", "clumsy", "doubles", "triples"]:
			var session: GameSession = _start_park(i)
			var ticks: int = 0
			while ticks < 120 * TICKS and not session.is_finished:
				if ticks == 0 or session.bike.is_crashed or session.is_stalled():
					if ticks > 0:
						session.retry()
					session.rider = _make_stunt_rider(who, session)
				await physics_frame
				ticks += 1
				if session.rider is HumanRider:
					(session.rider as HumanRider).advance()
			var is_complete: bool = session.falls_left > 0 and session.is_finished
			var medal: LevelData.Medal = (session.park.medal_for(session.tricks.score) if is_complete
					else LevelData.Medal.NONE)
			var title: String = "%s, %s: %d points" % [session.park.title, who, session.tricks.score]
			match who:
				"gas":
					_check(title, medal == LevelData.Medal.NONE)
				"clumsy":
					_check(title, is_complete)
				"doubles":
					_check(title, medal >= LevelData.Medal.SILVER)
				"triples":
					_check(title, medal == LevelData.Medal.GOLD)
			session.free()
	return true


func _make_stunt_rider(who: String, session: GameSession) -> PlayerInput:
	if who == "gas":
		return FullGas.new()
	if who == "clumsy":
		var clumsy := HumanRider.new(session)
		clumsy.speed = 700.0
		return clumsy
	var rider := StuntRider.new(session)
	rider.greed = 2 if who == "doubles" else 3
	rider.error = 0.14
	return rider


func _test_third_fall_ends_a_stunt_run() -> bool:
	var app: App = _start_app()
	await process_frame
	app.ride_stunt(0)
	var session: GameSession = app.session
	var primary := app.find_child("Primary", true, false) as Button
	for left: int in [2, 1]:
		session.tricks.score = 20000
		session.bike.crash()
		await _seconds(0.5)
		_check("%d left" % left, session.falls_left == left and not session.is_finished)
		session.retry()
		_check("points since the gate are lost", session.tricks.score == 0)
	session.tricks.score = 20000
	session.bike.crash()
	await _seconds(0.5)
	_check("the third ends it", session.is_finished)
	_check("without a medal or a best", app.progress.best_style(&"park_first_air") == 0
			and not app.progress.is_finished(&"park_first_air")
			and app.progress.losses(&"park_first_air") == 1)
	_check("the button starts again", primary.is_visible_in_tree())
	session.restart()
	_check("with every fall", session.falls_left == GameSession.STUNT_FALLS
			and not session.is_finished)
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


func _test_parks_open_one_by_one() -> bool:
	var app: App = _start_app()
	await process_frame
	var list: StuntList = app.stunts
	var ids: Dictionary = {}
	for park: StuntPark in list.parks:
		ids[park.id] = true
		_check("medals of %s rise" % park.title, 0 < park.bronze and park.bronze < park.silver
				and park.silver < park.gold)
	_check("ids differ", ids.size() == list.parks.size())
	_check("closed at first", list.next_to_ride(app.progress, 0) == -1)
	_check("then only one is open", list.is_open(0, app.progress, 3)
			and not list.is_open(1, app.progress, 3))
	for i: int in list.patience:
		app.progress.record_loss(list.parks[0].id)
	_check("patience opens the next", list.is_open(1, app.progress, 3))
	for i: int in 3:
		app.progress.record_finish(app.catalog.levels[i].id, 90.0, true)
	var before: int = app.points()
	app.ride_stunt(0)
	app.session.tricks.score = list.parks[0].silver
	app.session.course.update_progress(app.session.level.finish_x)
	app.progress = PlayerProgress.new(_progress_path())
	_check("a medal is saved and worth points", list.points(app.progress) == 2
			and app.points() == before + 2)
	_check("the style goal does not count parks", app.progress.feat("style") == 0)
	(app.find_child("Primary", true, false) as Button).pressed.emit()
	_check("next park", app.session.park == list.parks[1])
	app.show_levels()
	_check("the list comes back to the parks",
			(app.find_child("StuntGrid", true, false) as Control).visible)
	var cards: Array[Node] = app.find_children("*", "StuntCard", true, false)
	_check("a card for each", cards.size() == list.parks.size() and not (cards[1] as Button).disabled
			and (cards[2] as Button).disabled)
	(cards[0] as Button).pressed.emit()
	_check("a card starts its park", app.session.park == list.parks[0])
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


func _test_stunts_fit_screens() -> bool:
	var screens: Dictionary[Vector2i, Vector4] = {
		Vector2i(1280, 720): Vector4.ZERO, Vector2i(1280, 960): Vector4.ZERO,
		Vector2i(1560, 720): Vector4(108, 0, 108, 39)}
	for size: Vector2i in screens:
		var viewport := SubViewport.new()
		viewport.size = size
		_world.add_child(viewport)
		var app: App = _start_app(viewport)
		var margins: Vector4 = screens[size]
		var safe := Rect2(margins.x, margins.y, size.x - margins.x - margins.z,
				size.y - margins.y - margins.w)
		(app.find_child("SafeArea", true, false) as SafeArea).apply(margins)
		app.level_select.show_page(LevelSelect.Page.STUNTS)
		await process_frame
		await process_frame
		_check_layout(app.level_select, safe, "parks at %s" % size)
		for card: Node in app.find_children("*", "StuntCard", true, false):
			if not (card as StuntCard).text_fits():
				_check("text fits on park %d at %s" % [card.get_index() + 1, size], false)
		for is_complete: bool in [false, true]:
			app.ride_stunt(1)
			(app.find_child("SafeArea", true, false) as SafeArea).apply(margins)
			app.session.tricks.score = 11500
			if is_complete:
				app.session.course.update_progress(app.session.level.finish_x)
			else:
				app.session.falls_left = 1
				app.session.bike.crash()
			for k: int in 15:
				await process_frame
			_check_layout(app.session, safe, "end of a park at %s" % size)
		viewport.queue_free()
		await process_frame
	DirAccess.remove_absolute(_progress_path())
	return true


func _test_rescue_brings_the_bike_level() -> bool:
	for tilt: float in [-1.6, 1.6]:
		var bike: Motorcycle = _spawn(Vector2(0, -4000))
		await _seconds(0.1)
		for body: RigidBody2D in [bike.chassis, bike.rear_wheel, bike.front_wheel]:
			var place: Vector2 = body.global_position - bike.chassis.global_position
			PhysicsServer2D.body_set_state(body.get_rid(), PhysicsServer2D.BODY_STATE_TRANSFORM,
					Transform2D(tilt, bike.chassis.global_position + place.rotated(tilt)))
		for i: int in roundi(1.2 * TICKS):
			bike.set_controls(0.0, 0.0, -signf(tilt))
			await physics_frame
		_check_range("tilt after leaning against %.1f" % tilt, absf(bike.chassis.rotation), 0.0, 0.5)
		bike.free()
	return true


## A bike that stops is caught, one that rides on is not, and the lava ends.
func _test_lava_chases_and_cools() -> bool:
	for speed: float in [0.0, 620.0]:
		var session: GameSession = load("res://scenes/main.tscn").instantiate()
		session.level = _make_flat_level()
		session.level.flows = PackedVector3Array([Vector3(900, 5000, 450)])
		_world.add_child(session)
		var pilot := Autopilot.new(session)
		session.rider = pilot
		var ticks: int = 0
		while ticks < 14 * TICKS and not session.bike.is_crashed and not session.is_finished:
			await physics_frame
			ticks += 1
			pilot.target_speed = speed if session.bike.chassis.global_position.x > 1500.0 else 500.0
			if speed == 0.0 and session.bike.chassis.global_position.x > 1500.0:
				pilot.max_speed = 20.0
		_check("lava catches a rider at %.0f: %s" % [speed, session.bike.is_crashed],
				session.bike.is_crashed == (speed == 0.0))
		session.restart()
		var flow: LavaFlow = session.course.find_children("*", "LavaFlow", true, false)[0]
		_check("it is gone after a restart", is_nan(flow.front))
		session.free()
	return true


func _test_hot_air_carries_the_bike() -> bool:
	var times: PackedFloat32Array = []
	for lift: float in [0.0, 600.0]:
		_add_flat_ground()
		var bike: Motorcycle = _spawn(Vector2(0, -500))
		var air := HotAir.new()
		air.lift = lift
		air.position = Vector2(-450, 0)
		_world.add_child(air)
		var ticks: int = 0
		while ticks < 5 * TICKS and not bike.rear_wheel.is_grounded:
			await physics_frame
			ticks += 1
		times.append(float(ticks) / TICKS)
		bike.free()
		air.free()
	_check("falls take %s s" % times, times[1] > times[0] * 1.35 and times[1] < times[0] * 1.7)
	return true


func _test_bombs_hit_who_does_not_dodge() -> bool:
	for speed: float in [450.0, 650.0, 900.0]:
		var session: GameSession = load("res://scenes/main.tscn").instantiate()
		session.level = _make_flat_level()
		session.level.bombs = PackedVector2Array([Vector2(4500, 975)])
		_world.add_child(session)
		var pilot := Autopilot.new(session)
		pilot.target_speed = speed
		pilot.max_speed = speed + 60.0
		session.rider = pilot
		var ticks: int = 0
		while (ticks < 16 * TICKS and not session.bike.is_crashed
				and session.bike.chassis.global_position.x < 5500.0):
			await physics_frame
			ticks += 1
		_check("a rider at %.0f is hit: %s" % [speed, session.bike.is_crashed],
				session.bike.is_crashed == (speed == 650.0))
		session.free()
	return true


func _make_flat_level() -> LevelData:
	var zone := SurfaceZone.new()
	zone.start_x = -500.0
	zone.surface = load("res://resources/surfaces/basalt.tres")
	var level := LevelData.new()
	level.zones = [zone]
	level.points = [Vector2(-500, 0), Vector2(10000, 0)]
	level.finish_x = 7500.0
	return level


func _test_fire_opens_after_five_levels() -> bool:
	var app: App = _start_app()
	await process_frame
	for i: int in 4:
		app.progress.record_finish(app.catalog.levels[i].id, 40.0, true)
	_check("closed after four", not app.catalog.is_unlocked(10, app.progress))
	app.progress.skip(app.catalog.levels[4].id)
	_check("open after five", app.catalog.is_unlocked(10, app.progress)
			and not app.catalog.is_unlocked(11, app.progress))
	_check("the list still leads to level 6", app.catalog.next_to_ride(app.progress) == 5)
	app.show_levels()
	_check("and shows the first chapter", _fire_page(app).visible == false)
	(app.find_child("ToFire", true, false) as Button).pressed.emit()
	_check("one tap turns to fire", _fire_page(app).visible)
	(_fire_page(app).find_children("*", "LevelCard", true, false)[0] as LevelCard).pressed.emit()
	await process_frame
	_check("its first level rides", app.session.level.id == &"ember_field")
	app.show_levels()
	_check("the list comes back to the same chapter", _fire_page(app).visible)
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


## The first screen has one large button that goes on where the player stopped.
func _test_game_opens_with_a_title() -> bool:
	var app: App = _start_app()
	app.show_title()
	await _seconds(1.0)
	_check("the title comes alone", app.title_screen != null and app.level_select == null
			and app.session == null)
	_check("the bike rides by itself", app.title_screen.bike.chassis.linear_velocity.x > 100.0)
	(app.title_screen.get_node("%Play") as Button).pressed.emit()
	_check("a new player rides the first level, with lessons", app.title_screen == null
			and app.session.level.id == &"first_light" and app.session.teaches)
	app.progress.record_finish(&"first_light", 40.0, true)
	app.show_title()
	(app.title_screen.get_node("%Play") as Button).pressed.emit()
	_check("later it goes on with the next", app.session.level == app.catalog.levels[1])
	for level: LevelData in app.catalog.levels:
		app.progress.record_finish(level.id, 40.0, true)
	app.show_title()
	_check("and then with a long road",
			(app.title_screen.get_node("%Play") as PlayButton).target == "Long Road 1")
	(app.title_screen.get_node("%Play") as Button).pressed.emit()
	_check("which starts", app.session != null and app.session.level not in app.catalog.levels)
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


func _test_title_leads_everywhere() -> bool:
	var app: App = _start_app()
	for way: String in ["ToLevels", "ToDuels", "ToStunts"]:
		app.show_title()
		(app.title_screen.get_node("%" + way) as Button).pressed.emit()
		_check("%s opens its page" % way, app.title_screen == null and app.level_select != null
				and (app.level_select.get_node({"ToLevels": "%Grid", "ToDuels": "%DuelGrid",
				"ToStunts": "%StuntGrid"}[way]) as Control).visible)
		(app.level_select.get_node("%ToTitle") as Button).pressed.emit()
		_check("and the menu button leads back", app.title_screen != null
				and app.level_select == null)
	(app.title_screen.get_node("%ToGarage") as Button).pressed.emit()
	_check("the garage opens", app.garage_screen != null)
	app.garage_screen.closed.emit()
	_check("and returns to the title", app.title_screen != null and app.garage_screen == null)
	(app.title_screen.get_node("%ToLastLight") as Button).pressed.emit()
	_check("Last Light starts", app.session != null and app.title_screen == null)
	app.show_title()
	var options := app.title_screen.get_node("%Options") as PauseMenu
	(app.title_screen.get_node("%OpenSettings") as Button).pressed.emit()
	_check("settings open without ride buttons", options.visible
			and not (options.get_node("%RestartLevel") as Control).visible)
	(options.get_node("%Toggles/Ghost") as Button).toggled.emit(false)
	(options.get_node("%Resume") as Button).pressed.emit()
	_check("and are saved", not options.visible and not GameSettings.new(_settings_path()).ghost)
	app.free()
	DirAccess.remove_absolute(_progress_path())
	DirAccess.remove_absolute(_settings_path())
	return true


func _test_title_fits_screens() -> bool:
	var screens: Dictionary[Vector2i, Vector4] = {
		Vector2i(1280, 720): Vector4.ZERO, Vector2i(1280, 960): Vector4.ZERO,
		Vector2i(1560, 720): Vector4(108, 0, 108, 39)}
	for size: Vector2i in screens:
		var viewport := SubViewport.new()
		viewport.size = size
		_world.add_child(viewport)
		var app: App = _start_app(viewport)
		app.show_title()
		var margins: Vector4 = screens[size]
		(app.title_screen.find_child("SafeArea", true, false) as SafeArea).apply(margins)
		var safe := Rect2(margins.x, margins.y, size.x - margins.x - margins.z,
				size.y - margins.y - margins.w)
		await process_frame
		await process_frame
		_check_layout(app.title_screen, safe, "title at %s" % size)
		var play := app.title_screen.get_node("%Play") as PlayButton
		_check("the button is above the row", not play.get_global_rect().intersects(
				(app.title_screen.get_node("%ToLevels") as Control).get_global_rect()))
		for i: int in app.catalog.levels.size():
			play.target = "%d  %s" % [i + 1, app.catalog.levels[i].title]
			if not play.text_fits():
				_check("%s fits on the button" % play.target, false)
		app.title_screen.get_node("%Options").call("open_settings", true)
		await process_frame
		await process_frame
		_check_layout(app.title_screen.get_node("%Options") as Node, safe, "settings at %s" % size)
		viewport.queue_free()
		await process_frame
	DirAccess.remove_absolute(_progress_path())
	return true


func _test_playtests_open_everything() -> bool:
	var app: App = _start_app()
	app.unlocks_all = true
	app.show_levels()
	await process_frame
	_check("every card is open", _level_cards(app.level_select).all(
			func(card: Node) -> bool: return not (card as Button).disabled))
	app.show_garage()
	_check("the whole garage too", app.garage_screen.find_children(
			"*", "GarageCard", true, false).all(
			func(card: Node) -> bool: return not (card as Button).disabled))
	_check("without changing results", app.points() == 0)
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


func _test_lessons_wait_for_the_player() -> bool:
	var app: App = _start_app()
	await process_frame
	app.ride(0)
	var text: Label = app.session.find_child("Toast", true, false)
	await _seconds(Hud.TIP_TIME + 1.0)
	_check("it still asks for gas: %s" % text.text,
			text.visible and text.text.begins_with("Hold Gas"))
	_check("without pads it names the key", text.text.ends_with("(Up)"))
	app.session.bike.crash()
	await process_frame
	_check("it hides behind no panel", not text.visible)
	app.session.retry()
	_check("and comes back", text.visible and text.text.begins_with("Hold Gas"))
	Input.action_press(&"ride_accelerate")
	await _seconds(RidingLesson.HOLD_TIME + 0.2)
	Input.action_release(&"ride_accelerate")
	_check("it ends once the gas was used", text.text == "Good")
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


func _test_lesson_lights_its_pad() -> bool:
	var app: App = _start_app()
	await process_frame
	app.ride(0)
	app.session.hud.use_touch()
	var pads: TouchControls = app.session.find_child("TouchControls", true, false)
	app.session.hud.show_lesson("Lean", RidingLesson.LEAN)
	for action: StringName in TouchControls.LEAN:
		_check("%s lights up" % action, pads._is_asked_for(action))
	_check("gas does not", not pads._is_asked_for(&"ride_accelerate"))
	app.session.hud.end_lesson(true)
	_check("nothing after the lesson", not pads._is_asked_for(&"ride_lean_back"))
	for level: LevelData in app.catalog.levels:
		for control: String in level.tip_controls:
			_check("%s names a real control: %s" % [level.id, control], control.is_empty()
					or not RidingLesson.key_name(control).is_empty())
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


func _test_crashes_are_explained() -> bool:
	var session: GameSession = _start_session("long_shadow")
	await _seconds(0.3)
	var bike: Motorcycle = session.bike
	var none := Vector2.ZERO
	# Cause, rotation, seconds since a jump, board, speed there, and words to expect.
	var cases: Array[Array] = [
		[&"", -1.4, 5.0, none, 0.0, "front rose"], [&"", 1.2, 5.0, none, 0.0, "over the front"],
		[&"", 0.9, 0.0, none, 0.0, "Lean back in the air"],
		[&"", -0.9, 0.0, none, 0.0, "Lean forward in the air"],
		[&"rock", 0.0, 5.0, none, 0.0, "rock"], [&"chase", 0.0, 5.0, none, 0.0, "lava"],
		[&"liquid", 0.0, 0.0, none, 0.0, "fell short"],
		[&"liquid", 0.0, 0.0, Vector2(bike.chassis.global_position.x - 500.0, 600), 400.0, "Too slow"],
		[&"liquid", 0.0, 0.0, Vector2(bike.chassis.global_position.x - 500.0, 600), 650.0, "fell short"]]
	for case: Array in cases:
		bike.crash_cause = case[0]
		bike.chassis.global_rotation = case[1]
		var text: String = CrashAdvice.explain(bike, 0.0, case[2], case[3], case[4], false)
		_check("%s: %s" % [case[5], text], text.contains(case[5]))
	bike.crash_cause = &""
	bike.chassis.global_rotation = 0.1
	_check("silent when unsure", CrashAdvice.explain(bike, 0.0, 5.0, none, 0.0, false).is_empty())
	return true


func _test_help_comes_after_five_falls() -> bool:
	var session: GameSession = _start_session("steps")
	session.course.update_progress(session.level.checkpoints[0])
	session.retry()
	for i: int in GameSession.HELP_AFTER:
		_check("no help after %d falls" % i, not session.bike.is_steadied)
		session.bike.crash()
		session.retry()
	_check("help after five", session.bike.is_steadied and not session.is_clean)
	session.restart()
	_check("starting over keeps it, and is not a clean ride",
			session.bike.is_steadied and not session.is_clean)
	session.course.update_progress(session.level.checkpoints[0])
	_check("it ends at the next checkpoint", not session.bike.is_steadied)
	session.restart()
	_check("a new start is clean again", session.is_clean and not session.bike.is_steadied)
	return true


func _test_new_chapter_has_an_opening() -> bool:
	var app: App = _start_app()
	await process_frame
	for i: int in 4:
		app.progress.record_finish(app.catalog.levels[i].id, 40.0, true)
	app.ride(4)
	app.session.elapsed = 40.0
	app.session.course.update_progress(app.session.level.finish_x)
	app.session.hud.next_requested.emit()
	_check("fire opens with a scene", app.chapter_opening != null and app.session == null
			and not app.chapter_opening.is_winter)
	await _seconds(3.0)
	_check("the bike rides through it", app.chapter_opening.bike.forward_speed() > 200.0
			and not app.chapter_opening.bike.is_crashed)
	(app.find_child("Later", true, false) as Button).pressed.emit()
	_check("later goes on to the next level", app.session.level == app.catalog.levels[5])
	app.session.elapsed = 40.0
	app.session.course.update_progress(app.session.level.finish_x)
	app.session.hud.next_requested.emit()
	_check("it comes only once", app.chapter_opening == null)
	app.progress.record_finish(app.catalog.levels[6].id, 40.0, true)
	app.ride(7)
	app.session.skip_requested.emit()
	_check("a skipped level opens winter too", app.chapter_opening.is_winter)
	(app.find_child("Ride", true, false) as Button).pressed.emit()
	_check("one tap rides it", app.session.level == app.catalog.levels[15])
	app.free()
	DirAccess.remove_absolute(_progress_path())
	_clear_ghosts()
	return true


func _test_chapter_opening_fits_screens() -> bool:
	for size: Vector2i in [Vector2i(1280, 720), Vector2i(1280, 960), Vector2i(1560, 720)]:
		var margins := Vector4(108, 0, 108, 39) if size.x == 1560 else Vector4.ZERO
		var viewport := SubViewport.new()
		viewport.size = size
		_world.add_child(viewport)
		var app: App = _start_app(viewport)
		for index: int in app.catalog.chapters():
			app.show_chapter(index, app.show_levels)
			(app.find_child("SafeArea", true, false) as SafeArea).apply(margins)
			await process_frame
			await process_frame
			_check_layout(app.chapter_opening, Rect2(margins.x, margins.y,
					size.x - margins.x - margins.z, size.y - margins.y - margins.w),
					"chapter %d at %s" % [index, size])
		viewport.queue_free()
		await process_frame
	DirAccess.remove_absolute(_progress_path())
	return true


## At the foot of a wall the bike rolls back and forth, so it never stands still.
func _test_rocking_bike_can_go_back() -> bool:
	var session: GameSession = _start_session("white_peak")
	session.course.update_progress(session.level.checkpoints[4])
	session.bike.position = Vector2(21000, session.terrain.height_at(21000) - 90.0)
	var pilot := Autopilot.new(session)
	pilot.target_speed = 550.0
	session.rider = pilot
	var ticks: int = 0
	while ticks < 15 * TICKS and not session.is_stalled() and not session.bike.is_crashed:
		await physics_frame
		ticks += 1
	_check("the way back is offered after %.1f s" % (float(ticks) / TICKS), session.is_stalled())
	session.retry()
	_check("and starts afresh", not session.is_stalled())
	return true


func _test_level_first_snow() -> bool:
	return await _ride_level("first_snow")


func _test_level_thin_ice() -> bool:
	return await _ride_level("thin_ice")


func _test_level_headwind() -> bool:
	return await _ride_level("headwind")


func _test_level_avalanche() -> bool:
	return await _ride_level("avalanche")


func _test_level_white_peak() -> bool:
	return await _ride_level("white_peak")


func _test_holding_gas_fails_first_winter_levels() -> bool:
	for id: String in ["first_snow", "thin_ice", "headwind"]:
		for offset: float in [0.0, 23.0, 46.0]:
			await _ride_with_full_gas(id, offset)
	return true


func _test_holding_gas_fails_last_winter_levels() -> bool:
	for id: String in ["avalanche", "white_peak"]:
		for offset: float in [0.0, 23.0, 46.0]:
			await _ride_with_full_gas(id, offset)
	return true


func _test_winter_levels_need_speed() -> bool:
	await _check_levels_need_speed(15, 20)
	return true


func _test_hopper_rides_winter_levels() -> bool:
	return await _bike_rides_levels(1, 15, 20)


func _test_hauler_rides_winter_levels() -> bool:
	return await _bike_rides_levels(2, 15, 20)


func _test_clumsy_rider_finishes_first_winter_levels() -> bool:
	return await _ride_clumsily(15, 18)


func _test_clumsy_rider_finishes_last_winter_levels() -> bool:
	return await _ride_clumsily(18, 20)


func _test_wind_moves_the_landing() -> bool:
	_add_flat_ground()
	var landings: PackedFloat32Array = []
	for push: float in [-300.0, 0.0, 300.0]:
		var bike: Motorcycle = _spawn(Vector2(0, -600))
		var wind := Wind.new()
		wind.push = push
		wind.width = 3000.0
		wind.position = Vector2(-1000, 0)
		_world.add_child(wind)
		for body: RigidBody2D in [bike.chassis, bike.rear_wheel, bike.front_wheel]:
			body.linear_velocity = Vector2(400, 0)
		var ticks: int = 0
		while ticks < 4 * TICKS and not bike.rear_wheel.is_grounded:
			await physics_frame
			ticks += 1
		landings.append(bike.chassis.global_position.x)
		bike.free()
		wind.free()
	_check("landings %s" % landings, landings[1] - landings[0] > 80.0
			and landings[2] - landings[1] > 80.0)
	return true


func _test_avalanche_follows_the_slope() -> bool:
	var session: GameSession = _start_session("avalanche")
	await _seconds(0.2)
	var snow: Avalanche = session.course.find_children("*", "Avalanche", true, false)[0]
	var slowest: float = INF
	var fastest: float = 0.0
	for i: int in 60:
		snow.front = lerpf(snow.start_x, snow.end_x, i / 60.0)
		slowest = minf(slowest, snow._pace_now())
		fastest = maxf(fastest, snow._pace_now())
	_check_range("fastest", fastest / snow.pace, 1.15, 1.35)
	_check_range("slowest", slowest / snow.pace, 0.65, 0.9)
	session.restart()
	session.course.update_progress(session.level.checkpoints[0])
	session.retry()
	var pilot := Autopilot.new(session)
	session.rider = pilot
	pilot.target_speed = 400.0
	pilot.max_speed = 430.0
	for i: int in 14 * TICKS:
		await physics_frame
		if session.bike.is_crashed:
			break
	_check("it catches a slow rider", session.bike.is_crashed and not is_nan(snow.front))
	return true


func _test_thin_ice_breaks_and_slides() -> bool:
	var session: GameSession = _start_session("thin_ice")
	var place: Vector3 = session.level.bridges[0]
	_check("the bridge is ice", session.course.find_children("*", "IceSheet", true, false).size()
			== session.level.bridges.size())
	session.bike.position.x = place.x + 300.0
	session.bike.position.y = session.terrain.height_at(place.x - 100.0) - GameSession.SPAWN_CLEARANCE
	await _seconds(0.3)
	session.rider = FullGas.new()
	await _seconds(0.6)
	_check_range("full gas on ice, px/s", session.bike.chassis.linear_velocity.x, 20.0, 260.0)
	await _seconds(2.5)
	_check("whoever stays goes under", session.bike.is_crashed)
	return true


func _test_winter_opens_after_eight_levels() -> bool:
	var app: App = _start_app()
	await process_frame
	for i: int in 7:
		app.progress.record_finish(app.catalog.levels[i].id, 40.0, true)
	_check("closed after seven", not app.catalog.is_unlocked(15, app.progress))
	app.progress.skip(app.catalog.levels[7].id)
	_check("open after eight", app.catalog.is_unlocked(15, app.progress)
			and not app.catalog.is_unlocked(16, app.progress))
	app.show_levels()
	(app.find_child("ToWinter", true, false) as Button).pressed.emit()
	var page := app.find_child("WinterGrid", true, false) as Control
	_check("one tap turns to winter", page.visible and not _fire_page(app).visible)
	var cards: Array[Node] = page.find_children("*", "LevelCard", true, false)
	_check("five levels", cards.size() == 5)
	(cards[0] as LevelCard).pressed.emit()
	await process_frame
	_check("its first level rides", app.session.level.id == &"first_snow")
	app.show_levels()
	_check("the list comes back to the same chapter",
			(app.find_child("WinterGrid", true, false) as Control).visible)
	app.free()
	DirAccess.remove_absolute(_progress_path())
	return true


func _fire_page(app: App) -> Control:
	return app.find_child("FireGrid", true, false) as Control


func _test_stalled_bike_can_go_back() -> bool:
	var session: GameSession = _start_session("long_shadow")
	session.course.update_progress(5320.0)
	session.retry()
	Input.action_press(&"ride_accelerate")
	await _seconds(0.3)
	Input.action_release(&"ride_accelerate")
	Input.action_press(&"ride_brake")
	await _seconds(4.0)
	Input.action_release(&"ride_brake")
	var button: Button = _button(session, "Restart")
	_check("the way back is offered", button.text == "Go back")
	button.pressed.emit()
	_check("one tap returns to the checkpoint", not session.is_clean
			and absf(session.bike.position.x - 5320.0) < 1.0)
	_check("then the button restarts again", button.text == "Restart")
	return true


func _test_long_road_opens_the_next() -> bool:
	var app: App = _start_app()
	await process_frame
	(app.find_child("LongRoad", true, false) as Button).pressed.emit()
	var session: GameSession = app.session
	_check("one tap starts road 1", session != null and session.level.id == &"road_1")
	var gates: PackedFloat32Array = session.level.checkpoints
	session.course.update_progress(gates[gates.size() / 2])
	session.retry()
	await _seconds(3.0)
	_check("the headlight is on at night", (session.bike.get_node("Visual") as BikeVisual).headlight > 0.9)
	session.course.update_progress(gates[gates.size() - 1])
	session.retry()
	var pilot := Autopilot.new(session)
	pilot.target_speed = 820.0
	pilot.max_speed = 920.0
	session.rider = pilot
	for i: int in 30 * TICKS:
		await physics_frame
		if session.is_finished:
			break
	_check("the finish counts", session.is_finished and app.progress.is_passed(&"road_1"))
	_check("road 2 is next", app.progress.next_road() == 2)
	app._ride_next()
	_check("and it starts", app.session.level.id == &"road_2")
	app.free()
	DirAccess.remove_absolute(_progress_path())
	_clear_ghosts()
	return true


## The catch must bring the wheels down from any point of a spin.
func _test_holding_longer_turns_more_flips() -> bool:
	_add_flat_ground()
	var most: int = 0
	for hold: float in [0.7, 0.85, 1.0, 1.15, 1.3, 1.45]:
		var bike: Motorcycle = _spawn(Vector2(0, -2600))
		var tricks := TrickTracker.new()
		var turns: PackedInt32Array = [0]
		tricks.flip_turned.connect(func(count: int, _points: int) -> void: turns[0] = count)
		await _seconds(0.1)
		bike.set_controls(0.0, 0.0, -1.0)
		var ticks: int = 0
		while not bike.rear_wheel.is_grounded and not bike.is_crashed and ticks < 4 * TICKS:
			await physics_frame
			ticks += 1
			tricks.advance(bike, 1.0 / TICKS)
			if ticks == roundi(hold * TICKS):
				bike.set_controls(0.0, 0.0, 0.0)
			if ticks == roundi((hold + 0.6) * TICKS):
				_check_range("upright 0.6 s after a hold of %.2f s, deg" % hold,
						absf(rad_to_deg(wrapf(bike.chassis.rotation, -PI, PI))), 0.0, 15.0)
		_check("%.2f s turns %d" % [hold, turns[0]], turns[0] >= most)
		most = turns[0]
		bike.free()
	_check("long holds reach three", most >= 3)
	return true


func _test_flips_are_worth_more_each() -> bool:
	for count: int in range(2, 7):
		var gain: int = TrickTracker.flip_points(count) - TrickTracker.flip_points(count - 1)
		_check("flip %d adds %d" % [count, gain], gain > TrickTracker.flip_points(1))
	_check("names", TrickTracker.flip_title(1, true) == "Backflip"
			and TrickTracker.flip_title(2, true) == "Double Backflip"
			and TrickTracker.flip_title(6, false) == "6 turns front flip")
	return true


## Rides Open Air and turns one backflip in its longest jump.
class Flipper:
	extends Autopilot
	var _turned: float = 0.0
	var _takeoff: float = 0.0

	func _init(session: GameSession) -> void:
		super(session)
		target_speed = 950.0
		max_speed = 1100.0

	func lean() -> float:
		var bike: Motorcycle = _session.bike
		if bike.rear_wheel.is_grounded or bike.front_wheel.is_grounded:
			_turned = 0.0
			_takeoff = bike.chassis.global_position.x
			return super()
		_turned += bike.chassis.angular_velocity / TICKS
		if absf(_takeoff - 12140.0) < 60.0:
			# Then let go, and let the catch finish the flip.
			return -1.0 if _turned > -3.8 else 0.0
		return super()


class FullGas:
	extends PlayerInput

	func throttle() -> float:
		return 1.0

	func brake() -> float:
		return 0.0

	func lean() -> float:
		return 0.0


class PulseCounter:
	extends Haptics
	var count: int = 0

	func _vibrate(_milliseconds: int, _strength: float) -> void:
		count += 1


## Tests must never read or change the player's own settings.
func _settings_path() -> String:
	return "user://test_settings_%d.cfg" % OS.get_process_id()


func _progress_path() -> String:
	return "user://test_progress_%d.cfg" % OS.get_process_id()


func _start_app(parent: Node = _world) -> App:
	DirAccess.remove_absolute(_progress_path())
	var app: App = load("res://scenes/app.tscn").instantiate()
	app.starts_at_title = false
	app.unlocks_all = false
	app.progress_path = _progress_path()
	app.settings_path = _settings_path()
	app.ghost_folder = _ghost_folder()
	_clear_ghosts()
	parent.add_child(app)
	return app


func _ghost_folder() -> String:
	return "user://test_ghosts_%d" % OS.get_process_id()


func _clear_ghosts() -> void:
	for file: String in DirAccess.get_files_at(_ghost_folder()) if DirAccess.dir_exists_absolute(
			_ghost_folder()) else PackedStringArray():
		DirAccess.remove_absolute(_ghost_folder().path_join(file))
	DirAccess.remove_absolute(_ghost_folder())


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
