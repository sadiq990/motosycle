class_name RivalRider
extends BikeVisual
## The opponent in a duel: a full bike and rider in their own colors, moved by a
## recorded ride. It passes through the player, so nobody is ever knocked off.

const NAME_HEIGHT: float = 66.0
const NAME_SIZE: int = 26
## Units around the screen where the rival is still drawn. The headlight is long.
const SCREEN_MARGIN: float = 700.0
const HEARING: float = 1700.0
const IDLE_PITCH: float = 0.75
const TOP_PITCH: float = 1.7
const TOP_SPEED: float = 900.0
const FONT: Font = preload("res://assets/fonts/Barlow-SemiBold.ttf")
const ENGINE: AudioStream = preload("res://assets/audio/engine_loop.wav")

var track: GhostTrack
var title: String = ""
var engine_pitch: float = 1.0
var name_color: Color = DARK
var name_edge: Color = PALE

var _now: PackedFloat32Array = []
var _is_near: bool = false
var _velocity: Vector2 = Vector2.ZERO
var _engine := AudioStreamPlayer2D.new()


func _ready() -> void:
	set_process(false)
	_engine.stream = ENGINE
	_engine.bus = &"Effects"
	_engine.max_distance = HEARING
	_engine.volume_db = -9.0
	add_child(_engine)


## Moves the rival to where they were this long after the start. Call it once per
## frame and not per physics tick, because each call draws the whole figure.
func show_at(seconds: float) -> void:
	var before: Vector2 = place()
	_now = track.at(seconds)
	_time = seconds
	var speed: float = 0.0
	if seconds > 0.1:
		var earlier: PackedFloat32Array = track.at(seconds - 0.1)
		_velocity = Vector2(_now[0] - earlier[0], _now[1] - earlier[1]) * 10.0
		speed = _velocity.length()
	_engine.position = place()
	var pitch: float = lerpf(IDLE_PITCH, TOP_PITCH, clampf(speed / TOP_SPEED, 0.0, 1.0))
	_engine.pitch_scale = lerpf(_engine.pitch_scale, pitch * engine_pitch, 0.12)
	if not _engine.playing and is_inside_tree():
		_engine.play()
	var was_near: bool = _is_near
	_is_near = get_viewport_rect().grow(SCREEN_MARGIN).has_point(get_viewport_transform() * place())
	# Leaving the screen needs one more redraw, to clear the old picture.
	if _is_near != was_near or (_is_near and before != place()):
		queue_redraw()


func place() -> Vector2:
	return Vector2(_now[0], _now[1]) if not _now.is_empty() else Vector2.ZERO


## The rear end of the bike, which is what counts at gates and at the finish.
func rear_x() -> float:
	return minf(_now[3], _now[5]) if not _now.is_empty() else -INF


func _draw() -> void:
	if _now.is_empty() or not _is_near:
		return
	var body := Transform2D(_now[2], place())
	# A recording has no wheel angles, but a rolling wheel turns with the distance.
	var rear := Transform2D(_now[3] / WHEEL_RADIUS, Vector2(_now[3], _now[4]))
	var front := Transform2D(_now[5] / WHEEL_RADIUS, Vector2(_now[5], _now[6]))
	var joints: PackedVector2Array = body * RiderPose.joints(_now[7])
	RiderFigure.draw_far_limbs(self, joints, gear)
	if headlight > 0.0:
		_draw_headlight(body)
	_draw_wheel(rear)
	_draw_wheel(front)
	_draw_suspension(body, rear.origin, front.origin)
	_draw_body(body)
	RiderFigure.draw_body(self, joints, body.get_rotation(), paint, gear, _velocity, _time)
	_draw_name(joints[RiderPose.Joint.HEAD])


## The name keeps its size on the screen while the camera zooms.
func _draw_name(head: Vector2) -> void:
	var zoom: float = maxf(get_viewport_transform().get_scale().x, 0.1)
	var width: float = FONT.get_string_size(title, HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE).x
	draw_set_transform(head - Vector2(0.0, NAME_HEIGHT - 26.0), 0.0, Vector2.ONE / zoom)
	var at := Vector2(-width * 0.5, 0.0)
	draw_string_outline(FONT, at, title, HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE, 8,
			Color(name_edge, 0.8))
	draw_string(FONT, at, title, HORIZONTAL_ALIGNMENT_LEFT, -1, NAME_SIZE, name_color)
	draw_set_transform(Vector2.ZERO)
