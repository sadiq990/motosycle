class_name Credits
extends Control
## Credits, and the license texts that must ship with the game. The engine
## reports its own licenses, so they stay right after an engine update.

const FONT_LICENSE: String = "res://assets/fonts/OFL.txt"
const HEADING_SIZE: int = 30
const LEGAL_SIZE: int = 20

## Longest time in milliseconds to spend laying out text in one frame.
const FRAME_BUDGET: int = 6

var _slice_start: int = 0

@onready var _list: VBoxContainer = %List
@onready var _scroll: ScrollContainer = %Scroll


func _ready() -> void:
	(%Close as Button).pressed.connect(hide)
	hide()


func open() -> void:
	# Built on first use, because the legal texts are long.
	if _list.get_child_count() == 0:
		_fill()
	_scroll.scroll_vertical = 0
	show()


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"ride_pause")):
		get_viewport().set_input_as_handled()
		hide()


## The first page appears at once. The rest arrives over the next frames,
## because laying it all out together would freeze the screen for a second.
func _fill() -> void:
	_slice_start = Time.get_ticks_msec()
	_add_heading("%s %s" % [ProjectSettings.get_setting("application/config/name"),
			ProjectSettings.get_setting("application/config/version")])
	_add_text("Bike, levels, art, and sound were made for this game.")
	_add_heading("Typeface")
	_add_text("Barlow, used under the SIL Open Font License 1.1.")
	await _add_legal(FileAccess.get_file_as_string(FONT_LICENSE))
	_add_heading("Engine")
	_add_text("Made with Godot Engine.")
	await _add_legal(Engine.get_license_text())
	_add_heading("Software inside the engine")
	for component: Dictionary in Engine.get_copyright_info():
		var lines: PackedStringArray = [component["name"]]
		for part: Dictionary in component["parts"]:
			for holder: String in part["copyright"]:
				lines.append("© " + holder)
			lines.append("License: " + part["license"])
		await _add_legal("\n".join(lines))
	var licenses: Dictionary = Engine.get_license_info()
	for title: String in licenses:
		_add_heading(title)
		await _add_legal(licenses[title])


func _add_heading(text: String) -> void:
	var label: Label = _add_text(text)
	label.add_theme_font_size_override(&"font_size", HEADING_SIZE)


func _add_legal(text: String) -> void:
	for paragraph: String in text.replace("\r", "").split("\n\n", false):
		var label: Label = _add_text(paragraph.strip_edges())
		label.add_theme_font_size_override(&"font_size", LEGAL_SIZE)
		# Asking for the size does the slow part now, inside the budget.
		label.get_minimum_size()
		if Time.get_ticks_msec() - _slice_start > FRAME_BUDGET:
			await get_tree().process_frame
			_slice_start = Time.get_ticks_msec()


func _add_text(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Lets a finger that lands on the text drag the page.
	label.mouse_filter = Control.MOUSE_FILTER_PASS
	_list.add_child(label)
	return label
