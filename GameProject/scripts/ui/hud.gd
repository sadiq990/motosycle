class_name Hud
extends CanvasLayer
## Ride information, and one panel shared by the crash and finish screens.
## It only displays values it is given.

## Start the level from the beginning.
signal restart_requested
## Continue from the last checkpoint, if there is one.
signal retry_requested

const PIXELS_PER_METRE: float = 86.0
const TOAST_TIME: float = 1.2
const FADE_TIME: float = 0.16
const PANEL_RISE: float = 24.0

var _toast_tween: Tween
var _panel_tween: Tween

@onready var _time: Label = %Time
@onready var _speed: Label = %Speed
@onready var _hint: Label = %Hint
@onready var _toast: Label = %Toast
@onready var _panel: Control = %Panel
@onready var _title: Label = %PanelTitle
@onready var _detail: Label = %PanelDetail
@onready var _primary: Button = %Primary
@onready var _secondary: Button = %Secondary


func _ready() -> void:
	(%Restart as Button).pressed.connect(restart_requested.emit)
	_primary.pressed.connect(retry_requested.emit)
	_secondary.pressed.connect(restart_requested.emit)
	_toast.hide()
	show_riding()


func show_riding() -> void:
	_panel.hide()


func show_crashed(has_checkpoint: bool) -> void:
	_show_panel("You crashed", "",
			"Back to checkpoint" if has_checkpoint else "Try again", has_checkpoint)


func show_finished(seconds: float, is_clean: bool) -> void:
	_show_panel(format_time(seconds),
			"Finished without a retry" if is_clean else "Finished", "Ride again", false)


func show_checkpoint(number: int, total: int) -> void:
	if _toast_tween:
		_toast_tween.kill()
	_toast.text = "Checkpoint %d of %d" % [number, total]
	_toast.modulate.a = 1.0
	_toast.show()
	_toast_tween = create_tween()
	_toast_tween.tween_property(_toast, "modulate:a", 0.0, FADE_TIME).set_delay(TOAST_TIME)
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
	_title.text = title
	_detail.text = detail
	_detail.visible = not detail.is_empty()
	_primary.text = primary
	_secondary.visible = has_secondary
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
