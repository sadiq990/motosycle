class_name GameSettings
extends RefCounted
## Player preferences, saved in one small file on the device.

signal changed

const SECTION: String = "settings"

## Loudness from 0 (off) to 1.
var volume: float = 0.8
var music: bool = true
var vibration: bool = true
## Also slow motion: both are strong movement that some players avoid.
var camera_shake: bool = true
var large_controls: bool = false
var swap_sides: bool = false
## Shows the best ride beside the player's own.
var ghost: bool = true

var _path: String


## A missing file, or a value of the wrong kind, leaves the default in place.
func _init(path: String) -> void:
	_path = path
	var file := ConfigFile.new()
	if not FileAccess.file_exists(path) or file.load(path) != OK:
		return
	volume = clampf(_read(file, "volume", volume), 0.0, 1.0)
	music = _read(file, "music", music)
	vibration = _read(file, "vibration", vibration)
	camera_shake = _read(file, "camera_shake", camera_shake)
	large_controls = _read(file, "large_controls", large_controls)
	swap_sides = _read(file, "swap_sides", swap_sides)
	ghost = _read(file, "ghost", ghost)


## Changes one value by name and tells everyone who shows or uses it.
func change(key: StringName, value: Variant) -> void:
	set(key, value)
	changed.emit()


## Sets the loudness of the whole game and switches the music.
func apply_sound() -> void:
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(volume, 0.001)))
	AudioServer.set_bus_mute(0, is_zero_approx(volume))
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Music"), not music)


func save() -> void:
	var file := ConfigFile.new()
	for key: String in ["volume", "music", "vibration", "camera_shake", "large_controls", "swap_sides",
			"ghost"]:
		file.set_value(SECTION, key, get(key))
	var error: Error = file.save(_path)
	if error != OK:
		push_warning("Settings were not saved: %s" % error_string(error))


func _read(file: ConfigFile, key: String, fallback: Variant) -> Variant:
	var value: Variant = file.get_value(SECTION, key, fallback)
	return value if typeof(value) == typeof(fallback) else fallback
