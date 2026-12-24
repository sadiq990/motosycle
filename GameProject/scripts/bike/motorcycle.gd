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

@export var tuning: BikeTuning

## Rider controls. Throttle and brake are 0 to 1; lean is -1 (back) to 1 (forward).
var throttle: float = 0.0
var brake: float = 0.0
var lean: float = 0.0

var is_crashed: bool = false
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
	_check_stuck(delta)
	rear_wheel.apply_suspension()
	front_wheel.apply_suspension()
	if _engine_throttle > 0.0:
		rear_wheel.apply_drive(_engine_throttle * _wheelie_headroom())
	if brake > 0.0:
		rear_wheel.apply_brake(tuning.rear_brake_torque * brake, delta)
		front_wheel.apply_brake(tuning.front_brake_torque * brake, delta)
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
func wear(model: BikeModel, paint: BikePaint) -> void:
	tuning = model.tuning
	($Audio as BikeAudio).engine_pitch = model.engine_pitch
	var visual: BikeVisual = $Visual
	visual.model = model
	visual.paint = paint


func set_controls(new_throttle: float, new_brake: float, new_lean: float) -> void:
	if is_crashed:
		return
	throttle = clampf(new_throttle, 0.0, 1.0)
	brake = clampf(new_brake, 0.0, 1.0)
	lean = clampf(new_lean, -1.0, 1.0)


func crash() -> void:
	if is_crashed:
		return
	set_controls(0.0, 0.0, 0.0)
	is_crashed = true
	# Crashes start inside a physics callback, where bodies cannot be added.
	_throw_rider.call_deferred(chassis.global_position, _previous_velocity,
			chassis.angular_velocity)
	crashed.emit()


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
	var is_tucking: bool = air_time > 0.0 and absf(rider_lean) > 0.95 and lean * rider_lean > 0.0
	if absf(lean) > 0.1 or air_time == 0.0:
		_is_catching = false
	elif _tuck_time > tuning.tuck_delay:
		_is_catching = true
	_tuck_time = _tuck_time + delta if is_tucking else 0.0
	_balance = tuning.balance_time if absf(lean) > 0.1 else maxf(_balance - delta, 0.0)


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


func _apply_lean() -> void:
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
