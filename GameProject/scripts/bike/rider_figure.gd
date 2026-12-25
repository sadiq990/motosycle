class_name RiderFigure
extends RefCounted
## Draws the rider from joint positions, seated or thrown, so both look the same.

const DARK := Color("1b2a30")
const FAR := Color("2f4a50")
const PALE := Color("f0e9db")
## The far arm and leg are the near ones, shifted.
const FAR_SHIFT := Vector2(6, -3)

## Points along a scarf, and how far it ripples.
const CLOTH_POINTS: int = 6
const RIPPLE: float = 0.16
## At this speed in px/s cloth streams straight back.
const STREAM_SPEED: float = 420.0


static func draw_far_limbs(canvas: CanvasItem, joints: PackedVector2Array,
		gear: RiderGear = null) -> void:
	var far: Color = gear.far if gear else FAR
	var moved: PackedVector2Array = Transform2D(0.0, FAR_SHIFT) * joints
	limb(canvas, moved[RiderPose.Joint.HIP], moved[RiderPose.Joint.KNEE], 6.0, 5.0, far)
	limb(canvas, moved[RiderPose.Joint.KNEE], moved[RiderPose.Joint.FOOT], 5.0, 4.0, far)
	limb(canvas, moved[RiderPose.Joint.SHOULDER], moved[RiderPose.Joint.ELBOW], 4.5, 3.5, far)
	limb(canvas, moved[RiderPose.Joint.ELBOW], moved[RiderPose.Joint.HAND], 3.5, 3.0, far)


static func draw_body(canvas: CanvasItem, joints: PackedVector2Array, head_angle: float,
		paint: BikePaint, gear: RiderGear = null, velocity: Vector2 = Vector2.ZERO,
		time: float = 0.0) -> void:
	var trousers: Color = gear.trousers if gear else DARK
	var boots: Color = gear.boots if gear else PALE
	var hip: Vector2 = joints[RiderPose.Joint.HIP]
	var shoulder: Vector2 = joints[RiderPose.Joint.SHOULDER]
	var knee: Vector2 = joints[RiderPose.Joint.KNEE]
	var foot: Vector2 = joints[RiderPose.Joint.FOOT]
	var elbow: Vector2 = joints[RiderPose.Joint.ELBOW]
	var hand: Vector2 = joints[RiderPose.Joint.HAND]

	if gear and gear.has_tail:
		_draw_tail(canvas, hip, velocity, time, paint)
	if gear and gear.has_pack:
		_draw_pack(canvas, hip, shoulder, paint)
	limb(canvas, hip, knee, 7.0, 5.5, trousers)
	limb(canvas, knee, foot, 5.5, 4.0, trousers)
	# Boot: a pale shaft over the lower shin, with the toe pointing forward.
	limb(canvas, knee.lerp(foot, 0.5), foot, 5.0, 5.0, boots)
	var toe: Vector2 = knee.direction_to(foot).rotated(-PI * 0.38) * 11.0
	limb(canvas, foot, foot + toe, 4.5, 3.0, boots)

	limb(canvas, hip, shoulder, 7.0, 9.0, paint.main)
	limb(canvas, hip, hip.lerp(shoulder, 0.12), 7.0, 7.0, DARK)
	var kind: RiderGear.Helmet = gear.helmet if gear else RiderGear.Helmet.PEAK
	var head := Transform2D(head_angle, joints[RiderPose.Joint.HEAD])
	if kind == RiderGear.Helmet.KNIGHT:
		_draw_cloth(canvas, head * HelmetFigure.plume_root(kind), velocity, time, 26.0, 4.5, 1.5,
				paint.main)
	if gear and gear.has_scarf:
		_draw_cloth(canvas, shoulder + Vector2(-2, -4), velocity, time, 34.0, 3.6, 2.4, paint.shade)
	HelmetFigure.draw(canvas, head, paint, kind)
	if gear and gear.has_scarf:
		limb(canvas, shoulder + Vector2(-3, -4), shoulder + Vector2(6, -5), 3.6, 3.6, paint.shade)
	limb(canvas, shoulder, elbow, 5.5, 4.5, paint.shade)
	limb(canvas, elbow, hand, 4.5, 3.5, paint.shade)
	if gear and gear.has_shoulder:
		_draw_shoulder(canvas, shoulder, kind)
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


## The way loose cloth points: back from the motion, and down at rest.
static func _stream(velocity: Vector2) -> Vector2:
	var share: float = clampf(velocity.length() / STREAM_SPEED, 0.0, 1.0)
	return Vector2(-0.35, 1.0).normalized().lerp(-velocity.normalized(), share).normalized()


## A strip that ripples more towards its free end.
static func _draw_cloth(canvas: CanvasItem, root: Vector2, velocity: Vector2, time: float,
		length: float, root_width: float, tip_width: float, color: Color) -> void:
	var along: Vector2 = _stream(velocity)
	var side: Vector2 = along.orthogonal()
	var before: Vector2 = root
	for i: int in range(1, CLOTH_POINTS + 1):
		var share: float = float(i) / CLOTH_POINTS
		var wave: float = sin(time * 11.0 - share * 5.0) * RIPPLE * share * length
		var at: Vector2 = root + along * length * share + side * wave
		limb(canvas, before, at, lerpf(root_width, tip_width, share - 1.0 / CLOTH_POINTS),
				lerpf(root_width, tip_width, share), color)
		before = at


static func _draw_tail(canvas: CanvasItem, hip: Vector2, velocity: Vector2, time: float,
		paint: BikePaint) -> void:
	# A tail keeps some life of its own, so it never points straight down.
	var along: Vector2 = (_stream(velocity) + Vector2(-0.9, -0.5)).normalized()
	along = along.rotated(sin(time * 5.0) * 0.14)
	var middle: Vector2 = hip + Vector2(-4, 0) + along * 17.0
	var tip: Vector2 = middle + along.rotated(0.45) * 13.0
	limb(canvas, hip + Vector2(-4, 0), middle, 3.0, 7.0, paint.main)
	limb(canvas, middle, tip, 7.0, 2.0, paint.main)
	limb(canvas, middle.lerp(tip, 0.62), tip, 4.2, 2.0, PALE)


static func _draw_pack(canvas: CanvasItem, hip: Vector2, shoulder: Vector2, paint: BikePaint) -> void:
	var up: Vector2 = hip.direction_to(shoulder)
	# A quarter turn from the spine, so it stays on the back when the rider tumbles.
	var back := Vector2(up.y, -up.x)
	var low: Vector2 = hip.lerp(shoulder, 0.35) + back * 11.0
	var high: Vector2 = hip.lerp(shoulder, 0.95) + back * 11.0
	limb(canvas, low, high, 7.0, 7.0, HelmetFigure.STEEL)
	limb(canvas, low.lerp(high, 0.35), low.lerp(high, 0.45), 7.0, 7.0, paint.main)


static func _draw_shoulder(canvas: CanvasItem, shoulder: Vector2, kind: RiderGear.Helmet) -> void:
	if kind == RiderGear.Helmet.VIKING:
		for tuft: Vector2 in [Vector2(-8, -1), Vector2(-3, 3), Vector2(3, 3), Vector2(7, -1),
				Vector2(0, -3)]:
			canvas.draw_circle(shoulder + tuft, 5.0, HelmetFigure.PALE.darkened(0.12), true, -1.0, true)
	else:
		canvas.draw_circle(shoulder, 8.0, HelmetFigure.STEEL_SHADE, true, -1.0, true)
		canvas.draw_circle(shoulder + Vector2(-0.5, -1), 6.4, HelmetFigure.STEEL, true, -1.0, true)
