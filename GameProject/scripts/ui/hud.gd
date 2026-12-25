class_name Hud
extends CanvasLayer
## Ride information, and one panel shared by the crash and finish screens.
## It only displays values it is given.

## Start the level from the beginning.
signal restart_requested
## Continue from the last checkpoint, if there is one.
signal retry_requested
signal pause_requested
signal next_requested
signal levels_requested
## The player has crashed often enough to be offered a way past.
signal skip_requested

const PIXELS_PER_METRE: float = 86.0
const TOAST_TIME: float = 1.2
const TITLE_TIME: float = 2.4
const TIP_TIME: float = 3.6
const FADE_TIME: float = 0.16
const PANEL_RISE: float = 24.0
const TRICK_TIME: float = 1.6
## The bar of a duel takes the place of the messages, so they move down.
const DUEL_SHIFT: float = 72.0
const INK := Color("14232a")
const PALE := Color("f0e9db")

var _is_pale: bool = false

var _toast_tween: Tween
var _panel_tween: Tween
var _trick_tween: Tween
## What the main button of the panel means right now.
## True on long roads, where starting over would cost minutes, and for a stalled bike.
var _returns_first: bool = false
var _primary_signal: Signal = retry_requested

@onready var _time: Label = %Time
@onready var _speed: Label = %Speed
@onready var _hint: Label = %Hint
@onready var _style: Label = %Style
@onready var _trick: Label = %Trick
@onready var _toast: Label = %Toast
@onready var _duel_bar: DuelBar = %DuelBar
@onready var _panel: Control = %Panel
@onready var _title: Label = %PanelTitle
@onready var _detail: Label = %PanelDetail
@onready var _primary: Button = %Primary
@onready var _secondary: Button = %Secondary
@onready var _skip: Button = %Skip
@onready var _levels: Button = %Levels
@onready var _medal: MedalBadge = %Medal
@onready var _touch: TouchControls = %TouchControls

@onready var pause_menu: PauseMenu = %PauseMenu


func _ready() -> void:
	(%Restart as Button).pressed.connect(_press_restart)
	(%Pause as Button).pressed.connect(pause_requested.emit)
	_primary.pressed.connect(func() -> void: _primary_signal.emit())
	_secondary.pressed.connect(restart_requested.emit)
	_skip.pressed.connect(skip_requested.emit)
	_levels.pressed.connect(levels_requested.emit)
	_toast.hide()
	_trick.hide()
	show_riding()
	# "--touch" lets a mouse try the touch controls on a computer.
	if "--touch" in OS.get_cmdline_user_args():
		Input.emulate_touch_from_mouse = true
		use_touch()
	elif OS.has_feature("mobile"):
		use_touch()


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and not is_touch():
		use_touch()


func is_touch() -> bool:
	return _touch.visible


## Shows the thumb pads. Their labels replace the keyboard hint.
func use_touch() -> void:
	_touch.show()
	hide_hint()


func set_controls_active(is_active: bool) -> void:
	_touch.is_active = is_active


func apply_settings(settings: GameSettings) -> void:
	_touch.is_large = settings.large_controls
	_touch.is_swapped = settings.swap_sides


func show_riding() -> void:
	_panel.hide()


## `advice` says why it happened. It may be empty.
func show_crashed(has_checkpoint: bool, advice: String = "") -> void:
	_show_panel("You crashed", advice,
			"Back to checkpoint" if has_checkpoint else "Try again", has_checkpoint)


func show_finished(seconds: float, is_clean: bool, level: LevelData, style: int = 0) -> void:
	var medal: LevelData.Medal = level.medal_for(seconds)
	var lines: PackedStringArray = ["Finished without a retry" if is_clean else "Finished"]
	if level.gold_time > 0.0:
		lines[0] = "%s. %s" % [LevelData.MEDAL_TITLES[medal], lines[0]]
		if medal < LevelData.Medal.GOLD:
			var next := (medal + 1) as LevelData.Medal
			lines.append("%s at %s" % [
					LevelData.MEDAL_TITLES[next], format_time(level.medal_time(next))])
	if style > 0:
		lines.append("Style %d" % style)
	_show_panel(format_time(seconds), "\n".join(lines), "Ride again", false)
	_medal.medal = medal
	_medal.visible = medal != LevelData.Medal.NONE


func start_duel(rival: Rival, my_color: Color) -> void:
	_duel_bar.rival_name = rival.title
	_duel_bar.rival_color = rival.paint.main
	_duel_bar.my_color = my_color
	_duel_bar.show()
	for label: Label in [_toast, _trick]:
		label.offset_top += DUEL_SHIFT
		label.offset_bottom += DUEL_SHIFT


## Shares of the track from 0 to 1, and the pixels the player is ahead.
func update_duel(mine: float, theirs: float, lead: float, delta: float) -> void:
	_duel_bar.update(mine, theirs, lead / PIXELS_PER_METRE, delta)


## A stunt park counts points and falls instead of seconds. Points that are not
## safe yet stand behind the score.
func update_stunt(points: int, pending: int, falls_left: int, speed: float) -> void:
	_time.text = format_points(points)
	if pending > 0:
		_time.text += "  +%s" % format_points(pending)
	_speed.text = "%d km/h" % roundi(speed / PIXELS_PER_METRE * 3.6)
	_style.text = "Falls left: %d" % falls_left
	_style.show()


func show_ring() -> void:
	_show_toast("Ring", TOAST_TIME * 0.5)


func show_fallen(falls_left: int) -> void:
	_show_panel("You fell", "%d %s left. Points since the last gate are lost." % [
			falls_left, "fall" if falls_left == 1 else "falls"], "Go on", true)


## The end of a stunt run. Only one that reached the finish earns a medal.
func show_stunt_over(park: StuntPark, points: int, is_complete: bool, best: int) -> void:
	var medal: LevelData.Medal = park.medal_for(points) if is_complete else LevelData.Medal.NONE
	var lines: PackedStringArray = []
	if is_complete:
		lines.append("New best" if points > best else "Best %s" % format_points(best))
		if medal < LevelData.Medal.GOLD:
			var next := (medal + 1) as LevelData.Medal
			lines.append("%s at %s" % [LevelData.MEDAL_TITLES[next], format_points(park.points_for(next))])
	else:
		lines.append("No falls left. Reach the finish to keep your points.")
	_show_panel("%s points" % format_points(points), "\n".join(lines), "Ride again", false)
	_medal.medal = medal
	_medal.visible = medal != LevelData.Medal.NONE
	_levels.show()


## Offers the park after this one.
func offer_next_park() -> void:
	_primary.text = "Next park"
	_primary_signal = next_requested
	_secondary.text = "Ride again"
	_secondary.show()


## 12500 becomes 12,500.
static func format_points(points: int) -> String:
	var text: String = str(points)
	for i: int in range(text.length() - 3, 0, -3):
		text = text.insert(i, ",")
	return text


func show_passing(text: String) -> void:
	_show_toast(text, TOAST_TIME)


## `margin` is the time ahead of the rival at the finish, below zero if behind.
func show_duel_over(rival: Rival, seconds: float, margin: float) -> void:
	var words: String = rival.after_losing if margin > 0.0 else rival.after_winning
	var result: String = "%.2f s %s" % [absf(margin), "ahead" if margin > 0.0 else "behind"]
	_show_panel("You win" if margin > 0.0 else "%s wins" % rival.title,
			"%s, %s\n\"%s\"" % [format_time(seconds), result, words], "Ride again", false)
	_levels.show()


## After a duel, the way on leads to the next rival.
func offer_next_rival(title: String) -> void:
	_primary.text = "Meet %s" % title
	_primary_signal = next_requested
	_secondary.text = "Ride again"
	_secondary.show()


## One more line on the panel.
func add_detail(text: String) -> void:
	_detail.text += "\n" + text
	_detail.show()


## Adds what only the level list knows to the finish panel.
func offer_levels(has_next: bool, is_best: bool) -> void:
	_levels.show()
	if is_best:
		_detail.text = "New best. " + _detail.text
	if has_next:
		_primary.text = "Next level"
		_primary_signal = next_requested
		_secondary.text = "Ride again"
		_secondary.show()


## Compares the style score on the finish panel with the best one.
func show_style_result(points: int, previous_best: int, is_best: bool) -> void:
	if points > 0:
		_detail.text += ", your best" if is_best else ". Best %d" % previous_best


## Names what new medals opened in the garage.
func show_opened(titles: PackedStringArray) -> void:
	if not titles.is_empty():
		_detail.text += "\nNew in the garage: %s" % ", ".join(titles)


## Shown in the ride, and kept on the panel if one is open.
func show_goals(titles: PackedStringArray) -> void:
	if titles.is_empty():
		return
	var text: String = "Goal reached: %s" % ", ".join(titles)
	if _panel.visible:
		_detail.text += "\n" + text
		_detail.show()
	else:
		_show_toast(text, TITLE_TIME)


## Adds a way past a level that has stopped being fun.
func offer_skip() -> void:
	_skip.show()


## Does what the main button does, for keyboards.
func press_primary() -> void:
	_primary.pressed.emit()


## `lead` is the time ahead of the ghost, or not a number without a ghost.
func show_checkpoint(number: int, total: int, lead: float = NAN) -> void:
	var text: String = "Checkpoint %d of %d" % [number, total]
	if not is_nan(lead):
		text += ", %.2f s %s" % [absf(lead), "ahead" if lead >= 0.0 else "behind"]
	_show_toast(text, TOAST_TIME)


func show_style(points: int) -> void:
	_style.visible = points > 0
	_style.text = "Style %d" % points


## The numbers of a Last Light ride: light left, distance, and speed.
func update_run(light: float, metres: int, speed: float) -> void:
	_time.text = "Light %.1f" % light
	_speed.text = "%d m, %d km/h" % [metres, roundi(speed / PIXELS_PER_METRE * 3.6)]


## Pale text with a dark outline, for a night sky.
func use_pale_text(is_pale: bool) -> void:
	if is_pale == _is_pale:
		return
	_is_pale = is_pale
	_duel_bar.is_pale = is_pale
	for label: Label in [_time, _speed, _style, _toast, _trick]:
		label.add_theme_color_override(&"font_color", PALE if is_pale else INK)
		label.add_theme_color_override(&"font_outline_color", Color(INK if is_pale else PALE, 0.8))


func show_light_gained(seconds: float) -> void:
	_show_toast("+%.1f s of light" % seconds, TOAST_TIME)


func show_run_over(metres: int, reason: String, style: int) -> void:
	_show_panel("%d m" % metres, reason + ("\nStyle %d" % style if style > 0 else ""), "Ride again", false)
	_levels.show()


## Adds what earlier rides decide to the end of a Last Light ride.
func show_run_result(today: int, best: int, is_best: bool) -> void:
	_detail.text += "\nYour farthest ride ever" if is_best else (
			"\nToday %d m. Best ever %d m" % [today, best])


## Counts the turns while the bike is still in the air. The points are a promise:
## they come only with a safe landing.
func show_flips(count: int, points: int) -> void:
	_pop_trick("%d %s  %d" % [count, "flip" if count == 1 else "flips", points],
			1.0 + 0.12 * mini(count, 5))


## A landed trick, with a small jump so it is felt without being read.
func show_trick(title: String, points: int, light: float = 0.0) -> void:
	_pop_trick("%s  +%d" % [title, points] if light <= 0.0 else (
			"%s  +%d, +%.1f s" % [title, points, light]), 1.0)


func _pop_trick(text: String, scale: float) -> void:
	if _trick_tween:
		_trick_tween.kill()
	_trick.text = text
	_trick.modulate.a = 1.0
	_trick.pivot_offset = _trick.size * 0.5
	_trick.scale = Vector2.ONE * scale * 0.75
	_trick.show()
	_trick_tween = create_tween()
	_trick_tween.tween_property(_trick, "scale", Vector2.ONE * scale, 0.2) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_trick_tween.tween_property(_trick, "modulate:a", 0.0, FADE_TIME).set_delay(TRICK_TIME)
	_trick_tween.tween_callback(_trick.hide)


func show_title(title: String, idea: String) -> void:
	_show_toast("%s: %s" % [title, idea.to_lower()], TITLE_TIME)


func show_tip(text: String) -> void:
	_show_toast(text, TIP_TIME)


## A tip that waits for the player to use a control. With pads the right one
## pulses, and without them the text names the key.
func show_lesson(text: String, control: StringName) -> void:
	_show_toast(text if is_touch() else "%s (%s)" % [text, RidingLesson.key_name(control)],
			TIP_TIME)
	_toast_tween.kill()
	_touch.lesson = control


func end_lesson(is_learned: bool) -> void:
	_touch.lesson = &""
	if is_learned:
		_show_toast("Good", TOAST_TIME * 0.5)
	else:
		_toast.hide()


func _show_toast(text: String, duration: float) -> void:
	if _toast_tween:
		_toast_tween.kill()
	_toast.text = text
	_toast.modulate.a = 1.0
	_toast.show()
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, FADE_TIME).set_delay(duration)
	_toast_tween.tween_callback(_toast.hide)


func hide_hint() -> void:
	_hint.hide()


func update_ride(seconds: float, speed: float) -> void:
	_time.text = format_time(seconds)
	_speed.text = "%d km/h" % roundi(speed / PIXELS_PER_METRE * 3.6)


static func format_time(seconds: float) -> String:
	# Work in whole hundredths, so 59.999 becomes 1:00.00 and not 0:60.00.
	var hundredths: int = roundi(seconds * 100.0)
	return "%d:%05.2f" % [floori(hundredths / 6000.0), (hundredths % 6000) / 100.0]


func _show_panel(title: String, detail: String, primary: String, has_secondary: bool) -> void:
	_hint.hide()
	_toast.hide()
	_trick.hide()
	_title.text = title
	_detail.text = detail
	_detail.visible = not detail.is_empty()
	_primary.text = primary
	_primary_signal = retry_requested
	_secondary.text = "Start over"
	_secondary.visible = has_secondary
	_skip.hide()
	_levels.hide()
	_medal.hide()
	_panel.show()
	_animate_panel()


## Movement only. The buttons work from the first frame.
func _animate_panel() -> void:
	if _panel_tween:
		_panel_tween.kill()
	_panel.modulate.a = 0.0
	_panel_tween = create_tween().set_parallel()
	_panel_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_panel_tween.tween_property(_panel, "modulate:a", 1.0, FADE_TIME)
	_panel_tween.tween_method(_place_panel, PANEL_RISE, 0.0, FADE_TIME)


func _place_panel(offset: float) -> void:
	_panel.offset_top = offset
	_panel.offset_bottom = offset


## Chooses whether the button at the top returns to the last checkpoint or to
## the start.
func set_returns_first(returns_first: bool) -> void:
	_returns_first = returns_first
	(%Restart as Button).text = "Go back" if returns_first else "Restart"


func show_stalled() -> void:
	set_returns_first(true)
	_show_toast("Too slow. Go back for a run-up.", TITLE_TIME)


func _press_restart() -> void:
	if _returns_first:
		retry_requested.emit()
	else:
		restart_requested.emit()
