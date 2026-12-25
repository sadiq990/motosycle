class_name TitleScreen
extends Showcase
## The first screen of the game. One tap on Play goes on where the player
## stopped. The player's bike rides behind it, from day into the night.

signal play_chosen
signal levels_chosen
signal last_light_chosen
signal duels_chosen
signal stunts_chosen
signal garage_chosen

const DAY_TIME: float = 140.0
## Below this darkness of the sky, dark text is easier to read than pale text.
const PALE_TEXT_FROM: float = 0.6
const INK := Color("14232a")
const PALE := Color("f0e9db")

var _target: String = ""
var _status: String = ""
var _settings: GameSettings
var _time: float = 0.0
var _is_pale: bool = false

@onready var _play: PlayButton = %Play
@onready var _options: PauseMenu = %Options


## Call it before adding the screen.
func setup(target: String, status: String, settings: GameSettings) -> void:
	_target = target
	_status = status
	_settings = settings
	# Leaves the left side of the screen to the name and the button.
	view_offset = Vector2(-185, -8)


func _ready() -> void:
	super()
	# The name is set once, in the project settings.
	(%GameName as Label).text = ProjectSettings.get_setting("application/config/name")
	(%Status as Label).text = _status
	_play.target = _target
	_play.pressed.connect(play_chosen.emit)
	(%ToLevels as Button).pressed.connect(levels_chosen.emit)
	(%ToLastLight as Button).pressed.connect(last_light_chosen.emit)
	(%ToDuels as Button).pressed.connect(duels_chosen.emit)
	(%ToStunts as Button).pressed.connect(stunts_chosen.emit)
	(%ToGarage as Button).pressed.connect(garage_chosen.emit)
	(%OpenSettings as Button).pressed.connect(func() -> void:
		_options.open_settings(OS.has_feature("mobile") or DisplayServer.is_touchscreen_available()))
	_options.setup(_settings)
	_options.resume_requested.connect(_options.close)
	_settings.changed.connect(_settings.apply_sound)
	_play.grab_focus(true)


func _process(delta: float) -> void:
	super(delta)
	_time += delta
	_backdrop.palette = JourneySky.at(minf(_time / DAY_TIME, 1.0))
	var darkness: float = _backdrop.palette.darkness()
	bike.set_headlight(darkness)
	if _is_pale != (darkness > PALE_TEXT_FROM):
		_is_pale = not _is_pale
		for label: Label in [%GameName, %Status]:
			label.add_theme_color_override(&"font_color", PALE if _is_pale else INK)
			label.add_theme_color_override(&"font_outline_color", Color(INK if _is_pale else PALE, 0.5))
