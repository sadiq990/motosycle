class_name RiderPose
extends RefCounted
## Rider joint positions in chassis space, for a lean from -1 to 1.
## Drawing and hit shapes both read these, so they always agree.


static func hip(lean: float) -> Vector2:
	return Vector2(-20.0 + lean * 8.0, -26.0 - absf(lean) * 3.0)


static func shoulder(lean: float) -> Vector2:
	return Vector2(-2.0 + lean * 12.0, -56.0 + maxf(lean, 0.0) * 5.0)


static func head(lean: float) -> Vector2:
	return shoulder(lean) + Vector2(6, -15)
