class_name RiderFigure
extends RefCounted
## Draws the rider from joint positions, seated or thrown, so both look the same.

const JERSEY := Color("f2541b")
const JERSEY_SHADE := Color("c73f10")
const DARK := Color("1b2a30")
const FAR := Color("2f4a50")
const PALE := Color("f0e9db")
## The far arm and leg are the near ones, shifted.
const FAR_SHIFT := Vector2(6, -3)

const _CHIN: PackedVector2Array = [
	Vector2(-4, 6), Vector2(8, 1), Vector2(14, 5), Vector2(12, 11), Vector2(2, 11)]
const _PEAK: PackedVector2Array = [
	Vector2(-2, -11), Vector2(7, -9), Vector2(19, -9), Vector2(18, -6), Vector2(6, -4)]


static func draw_far_limbs(canvas: CanvasItem, joints: PackedVector2Array) -> void:
	var moved: PackedVector2Array = Transform2D(0.0, FAR_SHIFT) * joints
	limb(canvas, moved[RiderPose.Joint.HIP], moved[RiderPose.Joint.KNEE], 6.0, 5.0, FAR)
	limb(canvas, moved[RiderPose.Joint.KNEE], moved[RiderPose.Joint.FOOT], 5.0, 4.0, FAR)
	limb(canvas, moved[RiderPose.Joint.SHOULDER], moved[RiderPose.Joint.ELBOW], 4.5, 3.5, FAR)
	limb(canvas, moved[RiderPose.Joint.ELBOW], moved[RiderPose.Joint.HAND], 3.5, 3.0, FAR)


static func draw_body(canvas: CanvasItem, joints: PackedVector2Array, head_angle: float) -> void:
	var hip: Vector2 = joints[RiderPose.Joint.HIP]
	var shoulder: Vector2 = joints[RiderPose.Joint.SHOULDER]
	var knee: Vector2 = joints[RiderPose.Joint.KNEE]
	var foot: Vector2 = joints[RiderPose.Joint.FOOT]
	var elbow: Vector2 = joints[RiderPose.Joint.ELBOW]
	var hand: Vector2 = joints[RiderPose.Joint.HAND]

	limb(canvas, hip, knee, 7.0, 5.5, DARK)
	limb(canvas, knee, foot, 5.5, 4.0, DARK)
	# Boot: a pale shaft over the lower shin, with the toe pointing forward.
	limb(canvas, knee.lerp(foot, 0.5), foot, 5.0, 5.0, PALE)
	var toe: Vector2 = knee.direction_to(foot).rotated(-PI * 0.38) * 11.0
	limb(canvas, foot, foot + toe, 4.5, 3.0, PALE)

	limb(canvas, hip, shoulder, 7.0, 9.0, JERSEY)
	limb(canvas, hip, hip.lerp(shoulder, 0.12), 7.0, 7.0, DARK)
	_draw_helmet(canvas, Transform2D(head_angle, joints[RiderPose.Joint.HEAD]))
	limb(canvas, shoulder, elbow, 5.5, 4.5, JERSEY_SHADE)
	limb(canvas, elbow, hand, 4.5, 3.5, JERSEY_SHADE)
	canvas.draw_circle(hand, 4.5, DARK, true, -1.0, true)


## A rounded bar that narrows from one end to the other.
static func limb(canvas: CanvasItem, from: Vector2, to: Vector2,
		from_radius: float, to_radius: float, color: Color) -> void:
	canvas.draw_circle(from, from_radius, color, true, -1.0, true)
	canvas.draw_circle(to, to_radius, color, true, -1.0, true)
	if from.distance_squared_to(to) < 1.0:
		return
	var side: Vector2 = from.direction_to(to).orthogonal()
	canvas.draw_colored_polygon([from + side * from_radius, to + side * to_radius,
			to - side * to_radius, from - side * from_radius], color)


static func _draw_helmet(canvas: CanvasItem, place: Transform2D) -> void:
	canvas.draw_circle(place.origin, 11.0, JERSEY, true, -1.0, true)
	canvas.draw_colored_polygon(place * _CHIN, PALE)
	limb(canvas, place * Vector2(4, -2), place * Vector2(10, -1), 4.0, 3.5, DARK)
	canvas.draw_colored_polygon(place * _PEAK, JERSEY_SHADE)
