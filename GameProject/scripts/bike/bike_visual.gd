class_name BikeVisual
extends Node2D
## Draws the bike and rider from the physics state. It never affects physics.

const ORANGE := Color("f2541b")
const ORANGE_DARK := Color("c73f10")
const DARK := Color("1b2a30")
const DARK_LIGHT := Color("2f4a50")
const METAL := Color("8fa3a4")
const PALE := Color("f0e9db")
const WHEEL_RADIUS: float = 28.0
const KNOBS: int = 20
const SPOKES: int = 9

const _TAIL: PackedVector2Array = [
	Vector2(-74, -36), Vector2(-48, -28), Vector2(-10, -20), Vector2(-10, -8),
	Vector2(-30, -11), Vector2(-52, -23)]
const _SEAT: PackedVector2Array = [
	Vector2(-52, -31), Vector2(-16, -26), Vector2(4, -30), Vector2(6, -22),
	Vector2(-12, -18), Vector2(-48, -26)]
const _SHROUD: PackedVector2Array = [
	Vector2(-14, -19), Vector2(4, -29), Vector2(28, -27), Vector2(38, -19),
	Vector2(30, 1), Vector2(18, 7), Vector2(8, -6), Vector2(-12, -7)]
const _SHROUD_SHADE: PackedVector2Array = [
	Vector2(8, -6), Vector2(33, -8), Vector2(30, 1), Vector2(18, 7)]
const _PLATE: PackedVector2Array = [
	Vector2(-45, -22), Vector2(-20, -16), Vector2(-20, -5), Vector2(-35, -8)]
const _FENDER: PackedVector2Array = [
	Vector2(36, -21), Vector2(62, -21), Vector2(88, -8), Vector2(86, -5),
	Vector2(60, -14), Vector2(37, -13)]
const _FRONT_PLATE: PackedVector2Array = [
	Vector2(37, -37), Vector2(43, -36), Vector2(49, -20), Vector2(40, -19)]
const _ENGINE: PackedVector2Array = [
	Vector2(-16, -4), Vector2(18, -2), Vector2(24, 10), Vector2(16, 21), Vector2(-14, 22),
	Vector2(-20, 10)]

@export var bike: Motorcycle


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var to_local_space: Transform2D = global_transform.affine_inverse()
	var body: Transform2D = to_local_space * bike.chassis.global_transform
	var rear: Transform2D = to_local_space * bike.rear_wheel.global_transform
	var front: Transform2D = to_local_space * bike.front_wheel.global_transform
	var joints: PackedVector2Array
	var head_angle: float = body.get_rotation()
	if bike.ragdoll:
		joints = to_local_space * bike.ragdoll.joints()
		head_angle = bike.ragdoll.head_angle() - global_rotation
	else:
		joints = body * RiderPose.joints(bike.rider_lean)
		RiderFigure.draw_far_limbs(self, joints)

	_draw_wheel(rear)
	_draw_wheel(front)
	_draw_suspension(body, rear.origin, front.origin)
	_draw_body(body)
	if bike.ragdoll:
		RiderFigure.draw_far_limbs(self, joints)
	RiderFigure.draw_body(self, joints, head_angle)


func _draw_wheel(wheel: Transform2D) -> void:
	draw_set_transform_matrix(wheel)
	for i: int in KNOBS:
		var direction: Vector2 = Vector2.from_angle(TAU * i / KNOBS)
		draw_line(direction * 24.0, direction * WHEEL_RADIUS, DARK, 5.0)
	draw_circle(Vector2.ZERO, 22.5, DARK, false, 7.0, true)
	draw_circle(Vector2.ZERO, 18.0, METAL, false, 2.5, true)
	for i: int in SPOKES:
		draw_line(Vector2.ZERO, Vector2.from_angle(TAU * i / SPOKES) * 18.0, METAL, 1.2, true)
	draw_circle(Vector2.ZERO, 8.0, METAL, false, 2.0, true)
	draw_circle(Vector2.ZERO, 5.0, DARK, true, -1.0, true)
	draw_set_transform_matrix(Transform2D.IDENTITY)


func _draw_suspension(body: Transform2D, rear_axle: Vector2, front_axle: Vector2) -> void:
	var pivot: Vector2 = body * Vector2(-8, 14)
	var shock_foot: Vector2 = pivot.lerp(rear_axle, 0.45)
	RiderFigure.limb(self, body * Vector2(-18, -10), shock_foot, 3.5, 3.0, DARK_LIGHT)
	RiderFigure.limb(self, pivot, rear_axle, 5.5, 3.5, METAL)
	draw_circle(rear_axle, 3.0, DARK, true, -1.0, true)

	var fork_top: Vector2 = body * Vector2(35, -28)
	RiderFigure.limb(self, fork_top, front_axle, 2.5, 3.5, METAL)
	RiderFigure.limb(self, fork_top, fork_top.lerp(front_axle, 0.5), 4.0, 4.0, DARK)
	draw_circle(front_axle, 3.0, DARK, true, -1.0, true)


func _draw_body(body: Transform2D) -> void:
	draw_set_transform_matrix(body)
	RiderFigure.limb(self, Vector2(33, -20), Vector2(16, 16), 3.0, 3.0, DARK_LIGHT)
	draw_colored_polygon(_ENGINE, DARK)
	draw_circle(Vector2(-3, 11), 7.5, DARK_LIGHT, true, -1.0, true)
	draw_circle(Vector2(-3, 11), 3.0, METAL, true, -1.0, true)
	draw_colored_polygon(_TAIL, ORANGE_DARK)
	RiderFigure.limb(self, Vector2(-14, 0), Vector2(-28, -3), 2.5, 3.0, METAL)
	RiderFigure.limb(self, Vector2(-28, -3), Vector2(-54, -15), 4.5, 5.0, METAL)
	draw_colored_polygon(_PLATE, PALE)
	draw_colored_polygon(_SEAT, DARK)
	draw_colored_polygon(_FENDER, ORANGE)
	draw_colored_polygon(_SHROUD, ORANGE)
	draw_colored_polygon(_SHROUD_SHADE, ORANGE_DARK)
	draw_colored_polygon(_FRONT_PLATE, PALE)
	RiderFigure.limb(self, Vector2(35, -27), Vector2(30, -38), 2.5, 2.5, DARK)
	RiderFigure.limb(self, Vector2(30, -38), Vector2(23, -39), 2.5, 2.5, DARK)
	draw_set_transform_matrix(Transform2D.IDENTITY)
