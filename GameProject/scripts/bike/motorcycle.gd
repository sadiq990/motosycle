class_name Motorcycle
extends Node2D
## Turns rider controls into forces on the chassis and wheels, and reports
## what happened. It knows nothing about input devices, levels, or interface.

signal crashed
signal landed(impact_speed: float, air_time: float)

## Contact gaps shorter than this are bumps, not jumps.
const MIN_AIR_TIME: float = 0.15
## Lying still on the bars or tail, with no rider contact, is also a crash.
## Without this the player could be stuck with no way on.
const OVERTURNED_TIME: float = 0.8
## So is hanging on the frame at an edge while the engine moves nothing.
const STRANDED_TIME: float = 2.0
const RESTING_SPEED: float = 60.0
## Range in radians over which the wheelie limit takes hold.
const WHEELIE_FADE: float = 0.35
## Seconds from the start of a tuck to its full effect.
const TUCK_RISE: float = 0.1
## How far ahead of the bike the rider looks for the landing, and the steepest
## landing the catch prepares for, in radians.
const CATCH_SIGHT: float = 1400.0
const CATCH_SLOPE: float = 0.9
## A jump that lasts less than this from here on has no room for a flip.
const FLIP_ROOM: float = 0.75
const LOOK_STEP: float = 0.075
## The wheels are this far below the centre of the bike.
const AXLE_DROP: float = 60.0
## A bike that stands on a vent still gets off it.
const THROW_FORWARD: float = 180.0
const STOPPIE_FADE: float = 0.25
## Farther from level than this in the air, a lean the other way is a rescue.
const RESCUE_ANGLE: float = 0.7
## Leaning back brings a raised rear wheel down this much harder.
const STOPPIE_RESCUE: float = 2.0

@export var tuning: BikeTuning

## Rider controls. Throttle and brake are 0 to 1; lean is -1 (back) to 1 (forward).
var throttle: float = 0.0
var brake: float = 0.0
var lean: float = 0.0

var is_crashed: bool = false
## What ended the ride if it was not the rider touching the ground: "rock",
## "chase", "liquid", or "fall".
var crash_cause: StringName = &""
## Help for a player who keeps falling: the rider steadies the bike all the time,
## and not only after the player leans.
var is_steadied: bool = false
var is_airborne: bool = false
var air_time: float = 0.0
## Lean after rider reaction time, for physics and drawing.
var rider_lean: float = 0.0
## The thrown rider. Null until a crash.
var ragdoll: RiderRagdoll

var _engine_throttle: float = 0.0
## Seconds left in which the rider steadies the bike.
var _balance: float = 0.0
## Seconds of full lean in one direction since takeoff.
var _tuck_time: float = 0.0
## True from letting go of a tuck until a wheel touches or the rider leans again.
var _is_catching: bool = false
## True while the player holds a lean that began as a rescue.
var _is_rescuing: bool = false
## True once this jump was long enough for a flip. It stays so until the landing.
var _has_flip_room: bool = false
## Slope of the landing just ahead, or not a number while none is near.
var _near_landing: float = NAN
var _overturned_time: float = 0.0
var _stranded_time: float = 0.0
var _previous_velocity: Vector2 = Vector2.ZERO

@onready var chassis: BikeChassis = $Chassis
@onready var rear_wheel: BikeWheel = $RearWheel
@onready var front_wheel: BikeWheel = $FrontWheel


func _ready() -> void:
	chassis.setup(tuning)
	rear_wheel.setup(chassis, $Chassis/RearSuspension as GrooveJoint2D, tuning)
	front_wheel.setup(chassis, $Chassis/FrontSuspension as GrooveJoint2D, tuning)
	chassis.rider_hit.connect(crash)


func _physics_process(delta: float) -> void:
	_update_rider(delta)
	_update_air_state(delta)
	_look_for_landing()
	_check_stuck(delta)
	rear_wheel.apply_suspension()
	front_wheel.apply_suspension()
	if _engine_throttle > 0.0:
		rear_wheel.apply_drive(_engine_throttle * _wheelie_headroom())
	if brake > 0.0:
		rear_wheel.apply_brake(tuning.rear_brake_torque * brake, delta)
		front_wheel.apply_brake(tuning.front_brake_torque * brake * _stoppie_headroom(), delta)
	else:
		rear_wheel.release_brake()
		front_wheel.release_brake()
	_apply_lean()
	_apply_drag()
	_previous_velocity = chassis.linear_velocity


## From 0, off, to 1.
func set_headlight(strength: float) -> void:
	($Visual as BikeVisual).headlight = strength


## Throws paint-colored puffs from the wheels.
func celebrate() -> void:
	($Effects as RideEffects).celebrate(($Visual as BikeVisual).paint.main)


## Takes the handling, sound, and looks of a bike. Call it before adding the bike.
func wear(model: BikeModel, paint: BikePaint, gear: RiderGear = null) -> void:
	tuning = model.tuning
	($Audio as BikeAudio).engine_pitch = model.engine_pitch
	var visual: BikeVisual = $Visual
	visual.model = model
	visual.paint = paint
	if gear:
		visual.gear = gear


func set_controls(new_throttle: float, new_brake: float, new_lean: float) -> void:
	if is_crashed:
		return
	throttle = clampf(new_throttle, 0.0, 1.0)
	brake = clampf(new_brake, 0.0, 1.0)
	lean = clampf(new_lean, -1.0, 1.0)


func crash(cause: StringName = &"") -> void:
	if is_crashed:
		return
	crash_cause = cause
	set_controls(0.0, 0.0, 0.0)
	is_crashed = true
	# Crashes start inside a physics callback, where bodies cannot be added.
	_throw_rider.call_deferred(chassis.global_position, _previous_velocity,
			chassis.angular_velocity)
	crashed.emit()


## Throws the whole bike up at this speed, as an eruption does. It keeps its
## forward speed, and little of its rotation, so every throw feels the same.
func throw_up(speed: float) -> void:
	for body: RigidBody2D in [chassis, rear_wheel, front_wheel]:
		body.linear_velocity = Vector2(maxf(body.linear_velocity.x, THROW_FORWARD), -speed)
	chassis.angular_velocity *= 0.2


## Throws the bike up from a trampoline. `along` is the forward speed that reaches
## the next one, or zero to keep the speed there is. The jump before is over.
func bounce(speed: float, along: float) -> void:
	throw_up(speed)
	chassis.angular_velocity = 0.0
	if along > 0.0:
		for body: RigidBody2D in [chassis, rear_wheel, front_wheel]:
			body.linear_velocity.x = along
	air_time = 0.0
	_tuck_time = 0.0
	_is_catching = false
	_is_rescuing = false


## Speeds up the whole bike along the ground by this much.
func push(speed: float) -> void:
	var way: Vector2 = rear_wheel.contact_normal.orthogonal()
	if way.x < 0.0:
		way = -way
	for body: RigidBody2D in [chassis, rear_wheel, front_wheel]:
		body.linear_velocity += way * speed


## Forward speed in pixels per second, measured along the bike.
func forward_speed() -> float:
	return chassis.linear_velocity.dot(chassis.global_transform.x)


func _throw_rider(centre: Vector2, velocity: Vector2, spin: float) -> void:
	if not is_inside_tree():
		return
	chassis.remove_rider_shapes()
	ragdoll = RiderRagdoll.new()
	add_child(ragdoll)
	ragdoll.setup(chassis.global_transform * RiderPose.joints(rider_lean), chassis.global_rotation,
			func(at: Vector2) -> Vector2:
				return velocity + spin * Vector2(centre.y - at.y, at.x - centre.x))


func _update_rider(delta: float) -> void:
	_engine_throttle = move_toward(_engine_throttle, throttle, delta / tuning.throttle_rise_time)
	rider_lean = move_toward(rider_lean, lean, delta / tuning.lean_time)
	chassis.pose_rider(rider_lean)
	var is_tucking: bool = (_has_flip_room and air_time > 0.0 and absf(rider_lean) > 0.95
			and not _is_rescuing
			and lean * rider_lean > 0.0 and (_tuck_time > 0.0 or _leans_away(rider_lean)))
	if air_time == 0.0 or _starts_again():
		_is_catching = false
	elif _tuck_time > tuning.tuck_delay and not is_tucking:
		_is_catching = true
	_tuck_time = _tuck_time + delta if is_tucking and not _is_catching else 0.0
	_update_rescue()
	if absf(lean) > 0.1 or is_steadied:
		_balance = tuning.balance_time
	elif air_time == 0.0:
		_balance = maxf(_balance - delta, 0.0)


## A bike that points far up or down, for example above a wall, comes back to
## level when the player leans against it, and stays there while the lean is held.
func _update_rescue() -> void:
	if air_time == 0.0 or absf(lean) < 0.1 or _tuck_time > 0.0 or _is_catching:
		_is_rescuing = false
	elif not _is_rescuing:
		_is_rescuing = _tilt() * signf(lean) < -RESCUE_ANGLE and absf(_tilt()) < PI * 0.8


## Angle from the landing slope, or from level if no landing is near.
func _tilt() -> float:
	var level: float = 0.0 if is_nan(_near_landing) else _near_landing
	return wrapf(chassis.global_rotation - level, -PI, PI)


## Only a lean away from level can grow into a flip. One that brings the bike back
## to level is a correction, however long the player holds it.
func _leans_away(direction: float) -> bool:
	return _tilt() * direction > 0.0


## While the rider catches a flip, leaning either way helps the catch. Once the
## bike is steady, a lean means something new.
func _starts_again() -> bool:
	return (absf(lean) > 0.1 and absf(chassis.angular_velocity) < 2.0
			and chassis.global_transform.y.y > 0.8)


func _update_air_state(delta: float) -> void:
	if not (rear_wheel.is_grounded or front_wheel.is_grounded):
		air_time += delta
		is_airborne = air_time >= MIN_AIR_TIME
		return
	if is_airborne:
		var wheel: BikeWheel = rear_wheel if rear_wheel.is_grounded else front_wheel
		landed.emit(maxf(-_previous_velocity.dot(wheel.contact_normal), 0.0), air_time)
	is_airborne = false
	air_time = 0.0


func _check_stuck(delta: float) -> void:
	var is_resting: bool = chassis.linear_velocity.length() < RESTING_SPEED
	var is_over: bool = chassis.global_transform.y.y < 0.0
	_overturned_time = _overturned_time + delta if is_resting and is_over else 0.0
	var is_hanging: bool = throttle > 0.5 and chassis.get_contact_count() > 0
	_stranded_time = _stranded_time + delta if is_resting and is_hanging else 0.0
	if _overturned_time >= OVERTURNED_TIME or _stranded_time >= STRANDED_TIME:
		crash()


## Follows the fall for a moment ahead, to tell a hop from a jump.
func _look_for_landing() -> void:
	_near_landing = NAN
	if air_time == 0.0:
		_has_flip_room = false
		return
	var gravity: float = chassis.get_gravity().y
	var from: Vector2 = chassis.global_position + Vector2.DOWN * AXLE_DROP
	var velocity: Vector2 = chassis.linear_velocity
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state
	for i: int in roundi(FLIP_ROOM / LOOK_STEP):
		var to: Vector2 = from + velocity * LOOK_STEP + Vector2.DOWN * (
				0.5 * gravity * LOOK_STEP * LOOK_STEP)
		var hit: Dictionary = space.intersect_ray(PhysicsRayQueryParameters2D.create(from, to, 1))
		if not hit.is_empty() and (hit["normal"] as Vector2).y < -0.3:
			_near_landing = (hit["normal"] as Vector2).angle() + PI * 0.5
			return
		velocity.y += gravity * LOOK_STEP
		from = to
	_has_flip_room = true


## In a hop, and at the end of a jump, a rider who balances sets the angle of the
## bike. Someone who only holds the gas gets no such help.
func _is_hopping() -> bool:
	if _is_rescuing:
		return true
	if _balance <= 0.0 or is_nan(_near_landing) or _is_catching:
		return false
	return not _has_flip_room or (_tuck_time == 0.0 and absf(chassis.angular_velocity) < 4.0
			and absf(wrapf(chassis.global_rotation - _near_landing, -PI, PI)) < 1.2)


func _apply_hop() -> void:
	var error: float = rider_lean * tuning.hop_angle - _tilt()
	chassis.apply_torque(tuning.chassis_inertia * tuning.hop_rate
			* (error * tuning.hop_rate - 2.0 * chassis.angular_velocity))


func _apply_lean() -> void:
	if _is_catching:
		return
	if _is_hopping():
		_apply_hop()
		return
	var grounded: bool = rear_wheel.is_grounded or front_wheel.is_grounded
	# Blended after takeoff, so the bike does not jerk when a wheel leaves the ground.
	var on_ground: float = (tuning.ground_lean_back_torque if rider_lean < 0.0
			else tuning.ground_lean_forward_torque)
	var available: float = lerpf(on_ground, tuning.air_lean_torque,
			clampf(air_time / MIN_AIR_TIME, 0.0, 1.0))
	var spin_in_lean_direction: float = chassis.angular_velocity * signf(rider_lean)
	var tuck: float = lerpf(1.0, tuning.tuck_boost,
			clampf((_tuck_time - tuning.tuck_delay) / TUCK_RISE, 0.0, 1.0))
	available *= tuck
	var headroom: float = clampf(1.0 - spin_in_lean_direction / (tuning.max_lean_rotation * tuck),
			0.0, tuning.counter_lean_boost)
	if grounded and rider_lean < 0.0:
		headroom *= _wheelie_headroom()
	elif rider_lean > 0.0:
		headroom *= _stoppie_headroom()
	if rider_lean < 0.0 and front_wheel.is_grounded and not rear_wheel.is_grounded:
		available *= STOPPIE_RESCUE
	chassis.apply_torque(rider_lean * available * headroom)


## Pitch away from the ground under the rear wheel, in radians. Positive is nose up.
func nose_up() -> float:
	var ground: float = rear_wheel.contact_normal.angle() + PI * 0.5
	return wrapf(ground - chassis.global_rotation, -PI, PI)


## Falls from 1 to 0 as a wheelie nears its limit, while the rider balances it.
## Both wheels down, or none, is not a wheelie.
func _wheelie_headroom() -> float:
	if _balance <= 0.0 or front_wheel.is_grounded or not rear_wheel.is_grounded:
		return 1.0
	return clampf((tuning.wheelie_limit - nose_up()) / WHEELIE_FADE, 0.0, 1.0)


## The same for the rear wheel: falls to 0 as the bike nears going over the bars.
func _stoppie_headroom() -> float:
	if rear_wheel.is_grounded or not front_wheel.is_grounded:
		return 1.0
	var ground: float = front_wheel.contact_normal.angle() + PI * 0.5
	var nose_down: float = wrapf(chassis.global_rotation - ground, -PI, PI)
	return clampf((tuning.stoppie_limit - nose_down) / STOPPIE_FADE, 0.0, 1.0)


## Brings the wheels under the bike after a flip, wherever the player let go.
## Holding on for too long is still a crash, because the catch needs time.
func _apply_catch() -> void:
	var spin: float = chassis.angular_velocity
	# Aim for the nearest upright from where the rotation would stop by itself.
	var coast: float = chassis.global_rotation + spin / tuning.catch_rate
	var turns_left: float = wrapf(_landing_slope() - coast, -PI, PI) + spin / tuning.catch_rate
	chassis.apply_torque(tuning.chassis_inertia * tuning.catch_rate
			* (turns_left * tuning.catch_rate - 2.0 * spin))


## Slope of the ground the bike is falling towards, or level if none is near.
func _landing_slope() -> float:
	var from: Vector2 = chassis.global_position
	var query := PhysicsRayQueryParameters2D.create(from,
			from + chassis.linear_velocity.normalized() * CATCH_SIGHT, 1)
	var hit: Dictionary = get_world_2d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return 0.0
	return clampf((hit["normal"] as Vector2).angle() + PI * 0.5, -CATCH_SLOPE, CATCH_SLOPE)


func _apply_drag() -> void:
	var velocity: Vector2 = chassis.linear_velocity
	chassis.apply_central_force(-velocity * velocity.length() * tuning.aero_drag)
	if _is_catching:
		_apply_catch()
	elif is_airborne:
		var drag: float = tuning.air_rotation_drag
		if _balance > 0.0:
			drag += tuning.air_settle_drag * (1.0 - absf(rider_lean))
		chassis.apply_torque(-chassis.angular_velocity * tuning.chassis_inertia * drag)
	elif _balance > 0.0 and rear_wheel.is_grounded and not front_wheel.is_grounded:
		chassis.apply_torque(
				-chassis.angular_velocity * tuning.chassis_inertia * tuning.wheelie_damping)
	elif (_balance > 0.0 or brake > 0.0) and front_wheel.is_grounded and not rear_wheel.is_grounded:
		chassis.apply_torque(
				-chassis.angular_velocity * tuning.chassis_inertia * tuning.stoppie_damping)
