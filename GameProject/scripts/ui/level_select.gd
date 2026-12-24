class_name LevelSelect
extends CanvasLayer
## The level list, and the first screen of the game. One tap starts a ride.

signal level_chosen(index: int)
signal last_light_chosen
signal garage_chosen

@onready var _grid: GridContainer = %Grid
@onready var _count: Label = %Count
@onready var _credits: Credits = %Credits


func _ready() -> void:
	# The name is set once, in the project settings.
	(%Title as Label).text = ProjectSettings.get_setting("application/config/name")
	(%OpenCredits as Button).pressed.connect(_credits.open)
	(%LastLight as Button).pressed.connect(last_light_chosen.emit)
	(%OpenGarage as Button).pressed.connect(garage_chosen.emit)


func setup(catalog: LevelCatalog, progress: PlayerProgress, unlock_all: bool = false) -> void:
	var next: int = catalog.next_to_ride(progress)
	for i: int in catalog.levels.size():
		var card := LevelCard.new()
		_grid.add_child(card)
		card.setup(i + 1, catalog.levels[i], progress,
				unlock_all or catalog.is_unlocked(i, progress), i == next)
		card.pressed.connect(level_chosen.emit.bind(i))
	_count.text = "%d of %d finished" % [catalog.finished_count(progress), catalog.levels.size()]
	(%LastLight as LastLightCard).setup(progress.best_run(DailyCourse.today()), progress.best_run())
	# Ready for the arrow keys, without a frame until one is used.
	(_grid.get_child(maxi(next, 0)) as Control).grab_focus(true)
