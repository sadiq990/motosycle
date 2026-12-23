class_name RiderRagdoll
extends Node2D
## The rider after a crash: jointed bodies that start in the riding pose with
## the bike's motion. They touch only solid ground, never the bike.

const LAYER: int = 8
const GROUND_MASK: int = 1
const HEAD_RADIUS: float = 11.0
const SPIN_DAMP: float = 2.5
## Response of a joint pushed past its limit, in radians per second.
const LIMIT_RATE: float = 30.0

var _torso: RigidBody2D
var _head: RigidBody2D
var _thigh: RigidBody2D
var _shin: RigidBody2D
var _upper_arm: RigidBody2D
var _forearm: RigidBody2D
var _limits: Array[JointLimit] = []


## `joints` are global positions. `motion` gives the velocity at a global point.
func setup(joints: PackedVector2Array, angle: float, motion: Callable) -> void:
	var hip: Vector2 = joints[RiderPose.Joint.HIP]
	var shoulder: Vector2 = joints[RiderPose.Joint.SHOULDER]
	var head: Vector2 = joints[RiderPose.Joint.HEAD]
	var knee: Vector2 = joints[RiderPose.Joint.KNEE]
	var elbow: Vector2 = joints[RiderPose.Joint.ELBOW]
	_torso = _add_bone(hip, shoulder, 8.0, 3.0, motion)
	_thigh = _add_bone(hip, knee, 6.0, 1.2, motion)
	_shin = _add_bone(knee, joints[RiderPose.Joint.FOOT], 5.0, 1.0, motion)
	_upper_arm = _add_bone(shoulder, elbow, 4.5, 0.7, motion)
	_forearm = _add_bone(elbow, joints[RiderPose.Joint.HAND], 4.0, 0.6, motion)
	var ball := CircleShape2D.new()
	ball.radius = HEAD_RADIUS
	_head = _add_body(ball, 0.0, head, angle, 1.0, motion)
	_head.inertia = 0.5 * HEAD_RADIUS * HEAD_RADIUS

	_pin(_torso, _head, shoulder.lerp(head, 0.3), 0.5)
	_pin(_torso, _thigh, hip, 1.1)
	_pin(_thigh, _shin, knee, 0.9)
	_pin(_torso, _upper_arm, shoulder, 1.6)
	_pin(_upper_arm, _forearm, elbow, 0.9)


## Stops joints from bending too far. The limits built into PinJoint2D added
## energy until the body flew apart, so these are damped springs instead.
func _physics_process(_delta: float) -> void:
	for limit: JointLimit in _limits:
		var bend: float = wrapf(limit.b.rotation - limit.a.rotation - limit.rest, -PI, PI)
		var excess: float = bend - clampf(bend, -limit.range_angle, limit.range_angle)
		if is_zero_approx(excess):
			continue
		var spin: float = limit.b.angular_velocity - limit.a.angular_velocity
		var torque: float = -minf(limit.a.inertia, limit.b.inertia) * (
				excess * LIMIT_RATE * LIMIT_RATE + spin * LIMIT_RATE)
		limit.b.apply_torque(torque)
		limit.a.apply_torque(-torque)


## Global joint positions, in the order `RiderFigure` expects.
func joints() -> PackedVector2Array:
	return [_end(_torso, -1.0), _end(_torso, 1.0), _head.global_position,
			_end(_thigh, 1.0), _end(_shin, 1.0), _end(_upper_arm, 1.0), _end(_forearm, 1.0)]


func head_angle() -> float:
	return _head.global_rotation


func _end(bone: RigidBody2D, side: float) -> Vector2:
	return bone.global_transform * Vector2(bone.get_meta(&"half_length") * side, 0.0)


func _add_bone(from: Vector2, to: Vector2, radius: float, weight: float,
		motion: Callable) -> RigidBody2D:
	var capsule := CapsuleShape2D.new()
	capsule.radius = radius
	capsule.height = from.distance_to(to) + radius * 2.0
	# Bones run along their local x axis; capsules run along y.
	var bone: RigidBody2D = _add_body(
			capsule, PI * 0.5, (from + to) * 0.5, (to - from).angle(), weight, motion)
	bone.inertia = weight * capsule.height * capsule.height / 12.0
	bone.set_meta(&"half_length", from.distance_to(to) * 0.5)
	return bone


func _add_body(shape: Shape2D, shape_angle: float, at: Vector2, angle: float, weight: float,
		motion: Callable) -> RigidBody2D:
	var body := RigidBody2D.new()
	body.collision_layer = LAYER
	body.collision_mask = GROUND_MASK
	body.mass = weight
	body.angular_damp = SPIN_DAMP
	body.linear_velocity = motion.call(at)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.rotation = shape_angle
	body.add_child(collision)
	add_child(body)
	body.global_position = at
	body.global_rotation = angle
	return body


func _pin(a: RigidBody2D, b: RigidBody2D, at: Vector2, limit: float) -> void:
	var joint := PinJoint2D.new()
	add_child(joint)
	joint.global_position = at
	joint.node_a = joint.get_path_to(a)
	joint.node_b = joint.get_path_to(b)
	var bend := JointLimit.new()
	bend.a = a
	bend.b = b
	bend.rest = b.rotation - a.rotation
	bend.range_angle = limit
	_limits.append(bend)


class JointLimit:
	var a: RigidBody2D
	var b: RigidBody2D
	var rest: float
	var range_angle: float
