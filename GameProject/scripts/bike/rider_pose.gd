class_name RiderPose
extends RefCounted
## Rider joint positions in chassis space, for a lean from -1 to 1.
## Drawing and hit shapes both read these, so they always agree.

enum Joint { HIP, SHOULDER, HEAD, KNEE, FOOT, ELBOW, HAND }

const FOOT := Vector2(-6, 14)
const HAND := Vector2(28, -38)


static func hip(lean: float) -> Vector2:
	return Vector2(-20.0 + lean * 8.0, -26.0 - absf(lean) * 3.0)


static func shoulder(lean: float) -> Vector2:
	return Vector2(-2.0 + lean * 12.0, -56.0 + maxf(lean, 0.0) * 5.0)


static func head(lean: float) -> Vector2:
	return shoulder(lean) + Vector2(6, -15)


## Every joint, indexed by `Joint`.
static func joints(lean: float) -> PackedVector2Array:
	var hips: Vector2 = hip(lean)
	var shoulders: Vector2 = shoulder(lean)
	return [hips, shoulders, head(lean), _bend(hips, FOOT, 25.0, 25.0, -1.0), FOOT,
			_bend(shoulders, HAND, 20.0, 20.0, 1.0), HAND]


## Two-bone joint position between two points. `side` picks the bend direction.
static func _bend(from: Vector2, to: Vector2, upper: float, lower: float, side: float) -> Vector2:
	var span: float = clampf(from.distance_to(to), 0.001, upper + lower - 0.001)
	var along: float = (upper * upper - lower * lower + span * span) / (2.0 * span)
	var height: float = sqrt(maxf(upper * upper - along * along, 0.0))
	var direction: Vector2 = from.direction_to(to)
	return from + direction * along - direction.orthogonal() * height * side
