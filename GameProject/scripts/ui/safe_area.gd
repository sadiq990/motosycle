class_name SafeArea
extends Control
## Keeps its children clear of the notch, rounded corners, and home indicator.


func _ready() -> void:
	get_viewport().size_changed.connect(_update)
	_update()


## `margins` holds the left, top, right, and bottom insets.
func apply(margins: Vector4) -> void:
	offset_left = margins.x
	offset_top = margins.y
	offset_right = -margins.z
	offset_bottom = -margins.w


## Converts the system's safe rectangle, in screen pixels, to interface units.
static func margins_for(safe: Rect2i, screen: Vector2i, view: Vector2) -> Vector4:
	if screen.x <= 0 or screen.y <= 0 or not safe.has_area():
		return Vector4.ZERO
	var unit: Vector2 = view / Vector2(screen)
	return Vector4(
			maxf(safe.position.x * unit.x, 0.0), maxf(safe.position.y * unit.y, 0.0),
			maxf((screen.x - safe.end.x) * unit.x, 0.0), maxf((screen.y - safe.end.y) * unit.y, 0.0))


func _update() -> void:
	# On a desktop the safe area is the screen without its taskbar, which says
	# nothing about this window.
	if OS.has_feature("mobile"):
		apply(margins_for(DisplayServer.get_display_safe_area(),
				DisplayServer.window_get_size(), get_viewport_rect().size))
