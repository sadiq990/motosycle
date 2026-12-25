class_name ChapterOpening
extends Showcase
## Shown once when a new chapter opens: the player's own bike rides into the new
## country while the volcano rises or the northern lights come up.

## Ride the first level of the chapter.
signal ride_chosen
## Go on with what the player was about to do.
signal later_chosen

const SNOW: SurfaceType = preload("res://resources/surfaces/snow.tres")
const FIRE_SKY: SkyPalette = preload("res://resources/skies/ember.tres")
const WINTER_SKY: SkyPalette = preload("res://resources/skies/polar.tres")
const RISE_TIME: float = 2.6
const TITLE_TIME: float = 0.6

var is_winter: bool = false
var first_level: String = ""

var _sky: SkyPalette


## Call it before adding the screen.
func setup(new_is_winter: bool, new_first_level: String) -> void:
	is_winter = new_is_winter
	first_level = new_first_level
	ground = SNOW if is_winter else ROCK


func _ready() -> void:
	super()
	_sky = (WINTER_SKY if is_winter else FIRE_SKY).duplicate()
	_backdrop.palette = _sky
	_backdrop.snow = 0.6 if is_winter else 0.0
	(%ChapterTitle as Label).text = "Winter" if is_winter else "Fire"
	(%Idea as Label).text = ("Thin ice, wind, and avalanches" if is_winter
			else "Lava, hot air, and falling rock")
	(%Ride as Button).text = "Ride %s" % first_level
	(%Ride as Button).pressed.connect(ride_chosen.emit)
	(%Later as Button).pressed.connect(later_chosen.emit)
	(%Ride as Button).grab_focus(true)
	bike.set_headlight(_sky.darkness())
	_rise(0.0)
	var tween: Tween = create_tween().set_parallel()
	tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_method(_rise, 0.0, 1.0, RISE_TIME)
	# Only the words move. The buttons work from the first frame.
	var words: Control = %Words
	words.modulate.a = 0.0
	tween.tween_property(words, "modulate:a", 1.0, TITLE_TIME)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ride_pause"):
		later_chosen.emit()


func _rise(share: float) -> void:
	if is_winter:
		_sky.aurora = share * WINTER_SKY.aurora
	else:
		_backdrop.volcano = share
		_backdrop.volcano_x = _camera.position.x
