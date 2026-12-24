class_name LevelSelect
extends CanvasLayer
## The level list, and the first screen of the game. One tap starts a ride.

signal level_chosen(index: int)
signal last_light_chosen
signal road_chosen
signal garage_chosen

@onready var _grid: GridContainer = %Grid
@onready var _count: Label = %Count
@onready var _credits: Credits = %Credits
@onready var _goals: GoalsPage = %GoalsPage


func _ready() -> void:
	# The name is set once, in the project settings.
	(%Title as Label).text = ProjectSettings.get_setting("application/config/name")
	(%OpenGoals as Button).pressed.connect(_goals.show)
	_goals.credits_requested.connect(_credits.open)
	(%LastLight as Button).pressed.connect(last_light_chosen.emit)
	(%LongRoad as Button).pressed.connect(road_chosen.emit)
	(%OpenGarage as Button).pressed.connect(garage_chosen.emit)


func setup(catalog: LevelCatalog, progress: PlayerProgress, goals: GoalList,
		unlock_all: bool = false) -> void:
	_goals.setup(goals, progress, catalog)
	(%OpenGoals as Button).text = "Goals %d/%d" % [
			goals.reached(progress, catalog).size(), goals.goals.size()]
	var next: int = catalog.next_to_ride(progress)
	for i: int in catalog.levels.size():
		var card := LevelCard.new()
		_grid.add_child(card)
		card.setup(i + 1, catalog.levels[i], progress,
				unlock_all or catalog.is_unlocked(i, progress), i == next)
		card.pressed.connect(level_chosen.emit.bind(i))
	_count.text = "%d of %d finished" % [catalog.finished_count(progress), catalog.levels.size()]
	(%LastLight as ModeCard).setup("Last Light", _last_light_status(progress), false)
	(%LongRoad as ModeCard).setup("Long Road", "Ride road %d" % progress.next_road(), true)
	# Ready for the arrow keys, without a frame until one is used.
	(_grid.get_child(maxi(next, 0)) as Control).grab_focus(true)


func _last_light_status(progress: PlayerProgress) -> String:
	var today: int = progress.best_run(DailyCourse.today())
	if today > 0:
		return "Today %d m" % today
	return "Best %d m" % progress.best_run() if progress.best_run() > 0 else "New track today"
