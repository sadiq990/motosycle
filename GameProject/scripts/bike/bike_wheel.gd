class_name BikeWheel
extends RigidBody2D
## One simulated wheel: ground contact, spring and damper, drive and brake torque.
##
## A GrooveJoint2D keeps the axle on its suspension line and provides the hard
## stops. This script supplies the forces along that line. The joint is the only
## source of the suspension geometry.

const MAX_CONTACTS: int = 4
## Shares of the torque that would stop a free wheel within one tick.
const BRAKE_HOLD_GAIN: float = 0.3
const BRAKE_DAMPING_GAIN: float = 0.9

var is_grounded: bool = false
var contact_point: Vector2 = Vector2.ZERO
var contact_normal: Vector2 = Vector2.UP
## Spring compression in pixels: 0 at full droop, `travel` at the top stop.
var compression: float = 0.0
var travel: float = 0.0
var radius: float = 0.0

var _chassis: RigidBody2D
var _tuning: BikeTuning
var _mount: Vector2
var _axis: Vector2
var _brake_hold: float = 0.0
var _ground: Object


func setup(chassis: RigidBody2D, joint: GrooveJoint2D, tuning: BikeTuning) -> void:
	_chassis = chassis
	_tuning = tuning
	_mount = joint.position
	_axis = joint.transform.y.normalized()
	travel = joint.length
	mass = tuning.wheel_mass
	radius = (($Shape as CollisionShape2D).shape as CircleShape2D).radius
	inertia = 0.5 * mass * radius * radius
	can_sleep = false
	contact_monitor = true
	max_contacts_reported = MAX_CONTACTS


func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	is_grounded = state.get_contact_count() > 0
	if is_grounded:
		contact_point = state.get_contact_collider_position(0)
		contact_normal = state.get_contact_local_normal(0)
		_ground = state.get_contact_collider_object(0)


## The surface last touched, or null on an obstacle.
func surface() -> SurfaceType:
	if is_instance_valid(_ground) and _ground.has_meta(&"surface"):
		return _ground.get_meta(&"surface") as SurfaceType
	return null


## Tire speed over the ground. Positive when spinning, negative when locked.
func slip_speed() -> float:
	var forward: Vector2 = contact_normal.rotated(PI * 0.5)
	return angular_velocity * radius - linear_velocity.dot(forward)


## Pushes the wheel and the chassis apart with equal and opposite forces.
func apply_suspension() -> void:
	var axis: Vector2 = _chassis.global_transform.basis_xform(_axis)
	var arm: Vector2 = global_position - _chassis.global_position
	var mount_arm: Vector2 = _chassis.global_transform.basis_xform(_mount)
	compression = travel - (arm - mount_arm).dot(axis)

	# Velocity of the chassis at the axle: v + w x r.
	var spin: float = _chassis.angular_velocity
	var chassis_velocity: Vector2 = (
			_chassis.linear_velocity + Vector2(-spin * arm.y, spin * arm.x))
	var extension_rate: float = (linear_velocity - chassis_velocity).dot(axis)
	var ratio: float = clampf(compression / travel, 0.0, 1.0)
	var spring: float = (_tuning.spring_stiffness * maxf(compression, 0.0)
			* (1.0 + _tuning.spring_progression * ratio))
	var damping: float = (_tuning.rebound_damping if extension_rate > 0.0
			else _tuning.compression_damping)
	var force: Vector2 = axis * (spring - damping * extension_rate)
	apply_central_force(force)
	_chassis.apply_force(-force, arm)


## Spins the wheel forward. The chassis receives the opposite torque, which is
## what lifts the front wheel under power and pitches the bike in the air.
func apply_drive(throttle: float) -> void:
	var speed_ratio: float = clampf(angular_velocity / _tuning.max_wheel_speed, 0.0, 1.0)
	_apply_internal_torque(_tuning.engine_torque * throttle * (1.0 - speed_ratio * speed_ratio))


## Slows the wheel relative to the chassis and holds it once stopped.
##
## This is a proportional-integral hold. The integral part remembers the load
## from tick to tick; without it the bike would creep down slopes. The
## proportional part damps it; without that a wheel braked in the air chatters.
func apply_brake(max_torque: float, delta: float) -> void:
	var relative_spin: float = angular_velocity - _chassis.angular_velocity
	var stopping_torque: float = relative_spin * inertia / delta
	_brake_hold = clampf(
			_brake_hold - stopping_torque * BRAKE_HOLD_GAIN, -max_torque, max_torque)
	_apply_internal_torque(clampf(
			_brake_hold - stopping_torque * BRAKE_DAMPING_GAIN, -max_torque, max_torque))


func release_brake() -> void:
	_brake_hold = 0.0


func _apply_internal_torque(torque: float) -> void:
	apply_torque(torque)
	_chassis.apply_torque(-torque)
