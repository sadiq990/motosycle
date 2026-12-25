class_name TouchControls
extends Control
## Four thumb pads that press the same input actions as the keyboard.
##
## The areas that react are much larger than the pads: each lower corner of the
## screen is split between its two pads. A thumb can slide from one pad to its
## neighbour without lifting.

const LEAN: Array[StringName] = [&"ride_lean_back", &"ride_lean_forward"]
const PEDALS: Array[StringName] = [&"ride_brake", &"ride_accelerate"]
const LABELS: Dictionary[StringName, String] = {
	&"ride_lean_back": "Lean back", &"ride_lean_forward": "Lean forward",
	&"ride_brake": "Brake", &"ride_accelerate": "Gas"}
const PAD_SIZE: float = 136.0
const LARGE_PAD_SIZE: float = 172.0
const GAP: float = 20.0
const MARGIN: float = 28.0
## Touches above this share of the height belong to buttons, not pads.
const TOP_LIMIT: float = 0.38
const NO_PAD: int = -1
const PULSE_TIME: float = 1.0
const PULSE_REACH: float = 18.0

const FILL := Color(0.078, 0.137, 0.165, 0.42)
const FILL_PRESSED := Color(0.941, 0.914, 0.859, 0.92)
const OUTLINE := Color(0.941, 0.914, 0.859, 0.45)
const INK := Color("f0e9db")
const INK_PRESSED := Color("14232a")

var is_large: bool = false:
	set(value):
		is_large = value
		queue_redraw()
var is_swapped: bool = false:
	set(value):
		is_swapped = value
		_apply()
## While false the pads are hidden and press nothing, but fingers are still
## followed. A thumb held through a crash works again right after the retry.
var is_active: bool = false:
	set(value):
		is_active = value
		_apply()

## The control a lesson asks for. Its pad pulses until the player has used it.
var lesson: StringName = &"":
	set(value):
		lesson = value
		_pulse = 0.0
		queue_redraw()

var _pulse: float = 0.0
## Finger index to pad number, counted from the left of the screen.
var _fingers: Dictionary[int, int] = {}
var _pressed: Dictionary[StringName, bool] = {}


func _ready() -> void:
	# Fingers can lift while the game is paused.
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _notification(what: int) -> void:
	# The system may never report fingers that lift while the app is away.
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_EXIT_TREE:
		_fingers.clear()
		_apply()


func _process(delta: float) -> void:
	if visible and is_active and not lesson.is_empty():
		_pulse += delta
		queue_redraw()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and not touch.canceled:
			_fingers[touch.index] = _pad_at(touch.position)
		else:
			_fingers.erase(touch.index)
		_apply()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		var pad: int = _fingers.get(drag.index, NO_PAD)
		if pad != NO_PAD:
			_fingers[drag.index] = _slide(pad, drag.position.x)
			_apply()


func pad_rect(pad: int) -> Rect2:
	var side: float = LARGE_PAD_SIZE if is_large else PAD_SIZE
	var step: float = side + GAP
	var x: float = MARGIN + pad * step if pad < 2 else size.x - MARGIN - side - (3 - pad) * step
	return Rect2(x, size.y - MARGIN - side, side, side)


func action_of(pad: int) -> StringName:
	var is_lean: bool = (pad < 2) != is_swapped
	if is_lean:
		return LEAN[pad % 2]
	# Gas stays on the outer edge of the screen on either side.
	return PEDALS[1 - pad % 2] if is_swapped else PEDALS[pad % 2]


func _pad_at(at: Vector2) -> int:
	if at.y < get_viewport_rect().size.y * TOP_LIMIT:
		return NO_PAD
	return _slide(0 if at.x < get_viewport_rect().size.x * 0.5 else 2, at.x)


## Picks between the two pads on the same side of the screen as `pad`.
func _slide(pad: int, x: float) -> int:
	var first: int = 0 if pad < 2 else 2
	var boundary: float = global_position.x + pad_rect(first).end.x + GAP * 0.5
	return first if x < boundary else first + 1


func _apply() -> void:
	var held: Array = _fingers.values()
	for pad: int in 4:
		var action: StringName = action_of(pad)
		var wanted: bool = is_active and pad in held
		if wanted == _pressed.get(action, false):
			continue
		_pressed[action] = wanted
		if wanted:
			Input.action_press(action)
		else:
			Input.action_release(action)
	queue_redraw()


func _draw() -> void:
	if not is_active:
		return
	for pad: int in 4:
		var action: StringName = action_of(pad)
		var pressed: bool = _pressed.get(action, false)
		var area: Rect2 = pad_rect(pad)
		var box := StyleBoxFlat.new()
		box.bg_color = FILL_PRESSED if pressed else FILL
		box.set_corner_radius_all(28)
		# The outline keeps the pads visible over dark ground.
		box.border_color = OUTLINE
		box.set_border_width_all(2)
		draw_style_box(box, area)
		if _is_asked_for(action) and not pressed:
			_draw_pulse(area)
		var ink: Color = INK_PRESSED if pressed else INK
		_draw_icon(action, area.position + area.size * Vector2(0.5, 0.4), area.size.x * 0.2, ink)
		draw_string(get_theme_default_font(), area.position + Vector2(0, area.size.y - 18.0),
				LABELS[action], HORIZONTAL_ALIGNMENT_CENTER, area.size.x, 20, ink)


func _is_asked_for(action: StringName) -> bool:
	return action == lesson or (lesson == RidingLesson.LEAN and action in LEAN)


## A frame that grows away from the pad and fades, over and over.
func _draw_pulse(area: Rect2) -> void:
	var share: float = fposmod(_pulse, PULSE_TIME) / PULSE_TIME
	var frame := StyleBoxFlat.new()
	frame.draw_center = false
	frame.border_color = Color(INK, 1.0)
	frame.set_border_width_all(5)
	frame.set_corner_radius_all(28)
	draw_style_box(frame, area)
	frame.border_color = Color(INK, 1.0 - share)
	frame.set_corner_radius_all(roundi(28.0 + share * PULSE_REACH))
	draw_style_box(frame, area.grow(share * PULSE_REACH))


func _draw_icon(action: StringName, centre: Vector2, radius: float, ink: Color) -> void:
	match action:
		&"ride_lean_back":
			_draw_turn(centre, radius, -1.0, ink)
		&"ride_lean_forward":
			_draw_turn(centre, radius, 1.0, ink)
		&"ride_brake":
			draw_circle(centre, radius, ink, false, 5.0, true)
			draw_circle(centre, radius * 0.35, ink, true, -1.0, true)
		&"ride_accelerate":
			for shift: float in [-0.45, 0.45]:
				var tip: Vector2 = centre + Vector2((shift + 0.45) * radius, 0)
				draw_polyline([tip + Vector2(-0.8, -0.9) * radius, tip,
						tip + Vector2(-0.8, 0.9) * radius], ink, 6.0, true)


## An arc with an arrow head, turning the way the bike will rotate.
func _draw_turn(centre: Vector2, radius: float, direction: float, ink: Color) -> void:
	var low: Vector2 = centre + Vector2(0, radius * 0.45)
	var from: float = -PI * 0.5 - direction * 1.35
	var to: float = -PI * 0.5 + direction * 0.95
	draw_arc(low, radius * 1.15, from, to, 24, ink, 5.0, true)
	var tip: Vector2 = low + Vector2.from_angle(to + direction * 0.42) * radius * 1.15
	var along: Vector2 = Vector2.from_angle(to + direction * (PI * 0.5 + 0.2))
	var side: Vector2 = along.orthogonal() * radius * 0.45
	var base: Vector2 = tip - along * radius * 0.7
	draw_colored_polygon([tip, base + side, base - side], ink)
