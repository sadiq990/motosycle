class_name GhostRider
extends Node2D
## Draws the recorded best ride as one pale, outlined shape behind the bike. The
## outline keeps it visible on sky and hills, and orange stays with the real bike.

const FILL := Color("f0e9db")
const OUTLINE_WIDTH: float = 2.5

var track: GhostTrack
var outline: Color = Color("4c6d70")

var _now: PackedFloat32Array = []
var _shape := BikeModel.new()


func show_at(seconds: float) -> void:
	visible = track != null and seconds > 0.0 and seconds < track.finish_time
	if visible:
		_now = track.at(seconds)
		queue_redraw()


func _draw() -> void:
	if _now.is_empty():
		return
	# The larger dark figure shows only around the pale one.
	_draw_figure(outline, OUTLINE_WIDTH)
	_draw_figure(FILL, 0.0)


func _draw_figure(color: Color, grow: float) -> void:
	var body := Transform2D(_now[2], Vector2(_now[0], _now[1]))
	var rear := Vector2(_now[3], _now[4])
	var front := Vector2(_now[5], _now[6])
	for axle: Vector2 in [rear, front]:
		draw_circle(axle, 23.5, color, false, 7.0 + grow * 2.0, true)
		draw_circle(axle, 5.0 + grow, color, true, -1.0, true)
	RiderFigure.limb(self, body * Vector2(-8, 14), rear, 5.5 + grow, 3.5 + grow, color)
	RiderFigure.limb(self, body * Vector2(35, -28), front, 4.0 + grow, 3.5 + grow, color)
	for part: PackedVector2Array in [BikeVisual._ENGINE, _shape.shroud, _shape.tail,
			_shape.fender]:
		draw_colored_polygon(body * part, color)
		if grow > 0.0:
			var edge: PackedVector2Array = body * part
			edge.append(edge[0])
			draw_polyline(edge, color, grow * 2.0, true)
	var joints: PackedVector2Array = body * RiderPose.joints(_now[7])
	for bone: Vector3i in [Vector3i(0, 1, 8), Vector3i(0, 3, 6), Vector3i(3, 4, 5),
			Vector3i(1, 5, 5), Vector3i(5, 6, 4)]:
		RiderFigure.limb(self, joints[bone.x], joints[bone.y], bone.z + grow, bone.z + grow, color)
	draw_circle(joints[RiderPose.Joint.HEAD], 11.0 + grow, color, true, -1.0, true)
