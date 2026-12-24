class_name StuntCard
extends LevelCard
## One stunt park in the list. It counts points where a level counts seconds.

var _park_status: String = ""


func setup_park(number: int, park: StuntPark, progress: PlayerProgress, is_open: bool,
		is_next: bool, hint: String) -> void:
	setup(number, StuntCourse.build_park(park), progress, is_open, is_next)
	var best: int = progress.best_style(park.id)
	_badge.visible = best > 0
	_badge.medal = park.medal_for(best)
	_park_status = "Ride"
	if not is_open:
		_park_status = hint
	elif best > 0:
		_park_status = "%s points" % Hud.format_points(best)


func text_fits() -> bool:
	return super() and get_theme_font(&"font").get_string_size(_park_status,
			HORIZONTAL_ALIGNMENT_LEFT, -1, get_theme_font_size(&"font_size")).x <= size.x - PADDING * 2.0


func _status() -> String:
	return _park_status
