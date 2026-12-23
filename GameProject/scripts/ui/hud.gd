class_name Hud
extends CanvasLayer
## Ride information and the crash prompt. It only displays values it is given.

signal restart_requested

const PIXELS_PER_METRE: float = 86.0

@onready var _time: Label = %Time
@onready var _speed: Label = %Speed
@onready var _hint: Label = %Hint
@onready var _crash_panel: Control = %CrashPanel


func _ready() -> void:
	(%Restart as Button).pressed.connect(restart_requested.emit)
	(%Retry as Button).pressed.connect(restart_requested.emit)
	show_riding()


func show_riding() -> void:
	_crash_panel.hide()


func show_crashed() -> void:
	_hint.hide()
	_crash_panel.show()


func hide_hint() -> void:
	_hint.hide()


func update_ride(seconds: float, speed: float) -> void:
	_time.text = "%d:%05.2f" % [floori(seconds / 60.0), fmod(seconds, 60.0)]
	_speed.text = "%d km/h" % roundi(speed / PIXELS_PER_METRE * 3.6)
