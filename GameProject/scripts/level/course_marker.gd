class_name CourseMarker
extends Node2D
## A checkpoint flag, or the finish gate. The origin is on the ground.

const DARK := Color("14232a")
const PALE := Color("f0e9db")
const POLE: float = 170.0
const RAISE_TIME: float = 0.18

var is_finish: bool = false
## 0 is waiting, 1 is reached. Moves the flag up the pole and fills it.
var raised: float = 0.0:
	set(value):
		raised = value
		queue_redraw()

var _tween: Tween


func set_reached(reached: bool) -> void:
	if _tween:
		_tween.kill()
	if not reached:
		raised = 0.0
		return
	_tween = create_tween()
	_tween.tween_property(self, "raised", 1.0, RAISE_TIME).set_ease(Tween.EASE_OUT)


func _draw() -> void:
	draw_line(Vector2.ZERO, Vector2(0, -POLE), DARK, 5.0, true)
	if is_finish:
		_draw_checker()
		return
	var top: float = lerpf(-POLE * 0.62, -POLE, raised)
	var flag: PackedVector2Array = [
		Vector2(2, top), Vector2(54, top + 17.0), Vector2(2, top + 34.0)]
	draw_colored_polygon(flag, PALE.lerp(DARK, raised))
	flag.append(flag[0])
	draw_polyline(flag, DARK, 3.0, true)


func _draw_checker() -> void:
	const CELL: float = 14.0
	draw_rect(Rect2(0, -POLE, CELL * 6.0, CELL * 4.0), PALE)
	for row: int in 4:
		for column: int in 6:
			if (row + column) % 2 == 0:
				draw_rect(Rect2(column * CELL, -POLE + row * CELL, CELL, CELL), DARK)
