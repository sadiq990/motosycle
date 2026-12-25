class_name HelmetFigure
extends RefCounted
## Draws each kind of helmet, facing right, around the centre of the head. The
## colors of the paint stay the strongest ones, and steel and cloth are muted.

const DARK := Color("1b2a30")
const PALE := Color("f0e9db")
const STEEL := Color("a9b7b8")
const STEEL_SHADE := Color("77898b")
const GLASS := Color("35525b")
const RADIUS: float = 11.0

const _CHIN: PackedVector2Array = [
	Vector2(-4, 6), Vector2(8, 1), Vector2(14, 5), Vector2(12, 11), Vector2(2, 11)]
const _PEAK: PackedVector2Array = [
	Vector2(-2, -11), Vector2(7, -9), Vector2(19, -9), Vector2(18, -6), Vector2(6, -4)]
const _RACER_CHIN: PackedVector2Array = [
	Vector2(-6, 5), Vector2(11, 2), Vector2(13, 7), Vector2(8, 12), Vector2(-3, 11)]
const _RACER_FIN: PackedVector2Array = [Vector2(-3, -11), Vector2(-21, -10), Vector2(-10, 1)]
const _EAR_NEAR: PackedVector2Array = [Vector2(-10, -6), Vector2(-9, -23), Vector2(1, -10)]
const _EAR_FAR: PackedVector2Array = [Vector2(-1, -9), Vector2(4, -21), Vector2(9, -7)]
const _EAR_INSIDE: PackedVector2Array = [Vector2(-8, -9), Vector2(-8, -18), Vector2(-3, -10)]
const _MUZZLE: PackedVector2Array = [
	Vector2(-2, 5), Vector2(9, 0), Vector2(18, 3), Vector2(18, 8), Vector2(10, 12), Vector2(1, 11)]
const _KNIGHT_SNOUT: PackedVector2Array = [
	Vector2(1, -5), Vector2(11, -4), Vector2(19, 4), Vector2(11, 11), Vector2(0, 11)]
const _HORN_NEAR: PackedVector2Array = [
	Vector2(-7, -5), Vector2(-15, -9), Vector2(-17, -21), Vector2(-10, -14), Vector2(-3, -10)]
const _HORN_FAR: PackedVector2Array = [
	Vector2(4, -9), Vector2(10, -13), Vector2(14, -22), Vector2(16, -11), Vector2(9, -5)]
const _BEARD: PackedVector2Array = [
	Vector2(-3, 3), Vector2(11, 3), Vector2(12, 9), Vector2(7, 19), Vector2(1, 12)]


static func draw(canvas: CanvasItem, place: Transform2D, paint: BikePaint,
		kind: RiderGear.Helmet) -> void:
	match kind:
		RiderGear.Helmet.RACER:
			canvas.draw_colored_polygon(place * _RACER_FIN, paint.shade)
			_ball(canvas, place, paint.main)
			canvas.draw_colored_polygon(place * _RACER_CHIN, paint.shade)
			_bar(canvas, place, Vector2(-9, -5), Vector2(3, -9), 1.6, PALE)
			_bar(canvas, place, Vector2(2, -2), Vector2(9, -1), 4.6, DARK)
		RiderGear.Helmet.SCOUT:
			_ball(canvas, place, PALE)
			canvas.draw_colored_polygon(place * _half(RADIUS + 0.6), paint.main)
			_bar(canvas, place, Vector2(-11, -1), Vector2(9, -1), 1.6, DARK)
			_dot(canvas, place, Vector2(7, 0), 5.6, DARK)
			_dot(canvas, place, Vector2(7.5, 0), 3.8, STEEL)
		RiderGear.Helmet.FOX:
			canvas.draw_colored_polygon(place * _EAR_FAR, paint.shade)
			_ball(canvas, place, paint.main)
			canvas.draw_colored_polygon(place * _EAR_NEAR, paint.main)
			canvas.draw_colored_polygon(place * _EAR_INSIDE, DARK)
			canvas.draw_colored_polygon(place * _MUZZLE, PALE)
			_dot(canvas, place, Vector2(17.5, 4.5), 2.6, DARK)
			_bar(canvas, place, Vector2(4, -3), Vector2(9, -2), 3.6, DARK)
		RiderGear.Helmet.KNIGHT:
			_ball(canvas, place, STEEL)
			canvas.draw_colored_polygon(place * _KNIGHT_SNOUT, STEEL_SHADE)
			_bar(canvas, place, Vector2(2, -2), Vector2(12, 0), 1.7, DARK)
			for hole: Vector2 in [Vector2(9, 5), Vector2(6, 8), Vector2(12, 7)]:
				_dot(canvas, place, hole, 1.1, DARK)
			_dot(canvas, place, Vector2(-1, -1), 2.2, STEEL_SHADE)
		RiderGear.Helmet.ASTRONAUT:
			_dot(canvas, place, Vector2(-1, -1), 14.0, PALE)
			_bar(canvas, place, Vector2(3, -2), Vector2(6, 1), 8.0, GLASS)
			_bar(canvas, place, Vector2(5, -6), Vector2(9, -4), 1.6, PALE)
			_bar(canvas, place, Vector2(-10, 8), Vector2(6, 12), 2.4, paint.main)
		RiderGear.Helmet.VIKING:
			canvas.draw_colored_polygon(place * _HORN_FAR, PALE.darkened(0.15))
			canvas.draw_colored_polygon(place * _BEARD, paint.shade)
			_ball(canvas, place, PALE.darkened(0.08))
			canvas.draw_colored_polygon(place * _BEARD, paint.shade)
			_bar(canvas, place, Vector2(6, 0), Vector2(8, 0), 2.6, DARK)
			canvas.draw_colored_polygon(place * _half(RADIUS + 0.6), STEEL)
			_bar(canvas, place, Vector2(-10, -2), Vector2(10, -2), 2.2, paint.main)
			canvas.draw_colored_polygon(place * _HORN_NEAR, PALE)
		_:
			_ball(canvas, place, paint.main)
			canvas.draw_colored_polygon(place * _CHIN, PALE)
			_bar(canvas, place, Vector2(4, -2), Vector2(10, -1), 4.0, DARK)
			canvas.draw_colored_polygon(place * _PEAK, paint.shade)


## Where a plume is fixed, or not a number for helmets without one.
static func plume_root(kind: RiderGear.Helmet) -> Vector2:
	return Vector2(-3, -10) if kind == RiderGear.Helmet.KNIGHT else Vector2(NAN, NAN)


static func _ball(canvas: CanvasItem, place: Transform2D, color: Color) -> void:
	canvas.draw_circle(place.origin, RADIUS, color, true, -1.0, true)


static func _dot(canvas: CanvasItem, place: Transform2D, at: Vector2, radius: float,
		color: Color) -> void:
	canvas.draw_circle(place * at, radius, color, true, -1.0, true)


static func _bar(canvas: CanvasItem, place: Transform2D, from: Vector2, to: Vector2,
		radius: float, color: Color) -> void:
	RiderFigure.limb(canvas, place * from, place * to, radius, radius, color)


## The upper half of the head.
static func _half(radius: float) -> PackedVector2Array:
	var outline: PackedVector2Array = []
	for i: int in 13:
		outline.append(Vector2.from_angle(PI + PI * i / 12.0) * radius)
	return outline
