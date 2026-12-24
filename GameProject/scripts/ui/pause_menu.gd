class_name PauseMenu
extends Control
## Pause screen with the settings on it. It edits the settings it is given and
## reports what the player chose. It does not pause the game itself.

signal resume_requested
signal retry_requested
signal restart_requested
signal levels_requested

const TOGGLES: Dictionary[StringName, String] = {
	&"music": "Music", &"vibration": "Vibration", &"camera_shake": "Camera effects",
	&"large_controls": "Large controls", &"swap_sides": "Swap sides", &"ghost": "Best ride ghost"}
const TOUCH_ONLY: Array[StringName] = [&"vibration", &"large_controls", &"swap_sides"]

var _settings: GameSettings
var _toggles: Dictionary[StringName, Button] = {}

@onready var _back: Button = %Back
@onready var _volume: HSlider = %Volume
@onready var _volume_value: Label = %VolumeValue


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	(%Resume as Button).pressed.connect(resume_requested.emit)
	_back.pressed.connect(retry_requested.emit)
	(%RestartLevel as Button).pressed.connect(restart_requested.emit)
	(%LevelList as Button).pressed.connect(levels_requested.emit)
	_volume.value_changed.connect(_on_volume_changed)
	for key: StringName in TOGGLES:
		_add_toggle(key)
	hide()


func setup(settings: GameSettings) -> void:
	_settings = settings
	_volume.set_value_no_signal(settings.volume)
	_show_volume(settings.volume)
	for key: StringName in _toggles:
		_toggles[key].set_pressed_no_signal(settings.get(key))
		_show_toggle(key)


func open(has_checkpoint: bool, is_touch: bool) -> void:
	_back.visible = has_checkpoint
	for key: StringName in TOUCH_ONLY:
		_toggles[key].visible = is_touch
	show()


## Saves here, so a slider that is still moving does not write a file per step.
func close() -> void:
	if visible:
		hide()
		_settings.save()


func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ride_pause"):
		get_viewport().set_input_as_handled()
		resume_requested.emit()


func _add_toggle(key: StringName) -> void:
	var button := Button.new()
	button.name = String(key).to_pascal_case()
	button.toggle_mode = true
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(250, 82)
	button.toggled.connect(_on_toggled.bind(key))
	%Toggles.add_child(button)
	_toggles[key] = button


func _on_toggled(is_on: bool, key: StringName) -> void:
	_settings.change(key, is_on)
	_show_toggle(key)


func _on_volume_changed(value: float) -> void:
	_settings.change(&"volume", value)
	_show_volume(value)


func _show_toggle(key: StringName) -> void:
	_toggles[key].text = "%s: %s" % [TOGGLES[key], "On" if _settings.get(key) else "Off"]


func _show_volume(value: float) -> void:
	_volume_value.text = "Off" if is_zero_approx(value) else "%d%%" % roundi(value * 100.0)
