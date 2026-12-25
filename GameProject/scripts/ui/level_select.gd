class_name LevelSelect
extends CanvasLayer
## The level list, with a page for each chapter, the duels, and the stunt parks.
## One tap starts a ride.

signal level_chosen(index: int)
signal last_light_chosen
signal road_chosen
signal garage_chosen
signal title_chosen
signal duel_chosen(index: int)
signal stunt_chosen(index: int)

enum Page { FIRST, FIRE, DUELS, STUNTS, WINTER }

var _catalog: LevelCatalog

@onready var _grid: GridContainer = %Grid
@onready var _fire_grid: GridContainer = %FireGrid
@onready var _winter_grid: GridContainer = %WinterGrid
@onready var _duel_grid: GridContainer = %DuelGrid
@onready var _stunt_grid: GridContainer = %StuntGrid
@onready var _count: Label = %Count
@onready var _credits: Credits = %Credits
@onready var _goals: GoalsPage = %GoalsPage


func _ready() -> void:
	(%ToTitle as Button).pressed.connect(title_chosen.emit)
	(%OpenGoals as Button).pressed.connect(_goals.show)
	_goals.credits_requested.connect(_credits.open)
	(%ToFire as Button).pressed.connect(show_page.bind(Page.FIRE))
	(%ToWinter as Button).pressed.connect(show_page.bind(Page.WINTER))
	(%ToFirst as Button).pressed.connect(show_page.bind(Page.FIRST))
	(%ToDuels as Button).pressed.connect(show_page.bind(Page.DUELS))
	(%ToStunts as Button).pressed.connect(show_page.bind(Page.STUNTS))
	(%LastLight as Button).pressed.connect(last_light_chosen.emit)
	(%LongRoad as Button).pressed.connect(road_chosen.emit)
	(%OpenGarage as Button).pressed.connect(garage_chosen.emit)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ride_pause") and not _goals.visible and not _credits.visible:
		title_chosen.emit()


func setup(catalog: LevelCatalog, progress: PlayerProgress, goals: GoalList,
		unlock_all: bool = false, ridden: int = -1) -> void:
	_catalog = catalog
	_goals.setup(goals, progress, catalog)
	(%OpenGoals as Button).text = "Goals %d/%d" % [
			goals.reached(progress, catalog).size(), goals.goals.size()]
	var next: int = catalog.next_to_ride(progress)
	for i: int in catalog.levels.size():
		var card := LevelCard.new()
		_page_grid(_page_of(i)).add_child(card)
		card.setup(i + 1, catalog.levels[i], progress,
				unlock_all or catalog.is_unlocked(i, progress), i == next)
		card.pressed.connect(level_chosen.emit.bind(i))
	_count.text = "%d of %d finished" % [catalog.finished_count(progress), catalog.levels.size()]
	(%LastLight as ModeCard).setup("Last Light", _last_light_status(progress), false)
	(%LongRoad as ModeCard).setup("Long Road", "Ride road %d" % progress.next_road(), true)
	var is_open: bool = unlock_all or catalog.is_unlocked(catalog.first_chapter, progress)
	(%Chapter as ChapterPicture).status = ("Lava, hot air, falling rock" if is_open
			else "Opens after %d levels" % catalog.fire_needs)
	is_open = unlock_all or catalog.is_unlocked(catalog.winter_chapter, progress)
	(%WinterChapter as ChapterPicture).status = ("Ice, wind, avalanches" if is_open
			else "Opens after %d levels" % catalog.winter_needs)
	# The list opens where the player just was.
	var shown: int = ridden if ridden >= 0 else maxi(next, 0)
	show_page(_page_of(shown))
	# Ready for the arrow keys, without a frame until one is used.
	if next >= 0 and _page_of(next) == _page_of(shown):
		_card(next).grab_focus(true)


## One card for each rival. `is_shown` opens the page at once.
func setup_duels(list: RivalList, progress: PlayerProgress, unlock_all: bool,
		is_shown: bool) -> void:
	var passed: int = _catalog.passed_count(progress)
	var next: int = list.next_to_meet(progress, passed)
	for i: int in list.rivals.size():
		var rival: Rival = list.rivals[i]
		var is_open: bool = unlock_all or list.is_open(i, progress, passed)
		var status: String = "Race"
		if not is_open:
			status = ("Pass %d levels first" % list.needs if i == 0
					else "Beat %s first" % list.rivals[i - 1].title)
		elif progress.has_won(rival.level_id()):
			status = "Beaten in %s" % Hud.format_time(progress.best_time(rival.level_id()))
		var card := DuelCard.new()
		_duel_grid.add_child(card)
		card.setup(rival, status, is_open, i == next)
		card.pressed.connect(duel_chosen.emit.bind(i))
	if is_shown:
		show_page(Page.DUELS)
		if next >= 0:
			(_duel_grid.get_child(next) as Control).grab_focus(true)


## One card for each stunt park. `is_shown` opens the page at once.
func setup_stunts(list: StuntList, progress: PlayerProgress, unlock_all: bool,
		is_shown: bool) -> void:
	var passed: int = _catalog.passed_count(progress)
	var next: int = list.next_to_ride(progress, passed)
	for i: int in list.parks.size():
		var card := StuntCard.new()
		_stunt_grid.add_child(card)
		card.setup_park(i + 1, list.parks[i], progress,
				unlock_all or list.is_open(i, progress, passed), i == next,
				"Pass %d levels first" % list.needs if i == 0
				else "Finish %s first" % list.parks[i - 1].title)
		card.pressed.connect(stunt_chosen.emit.bind(i))
	if is_shown:
		show_page(Page.STUNTS)
		if next >= 0:
			(_stunt_grid.get_child(next) as Control).grab_focus(true)


## The page with this level.
func _page_of(index: int) -> Page:
	if index >= _catalog.winter_chapter:
		return Page.WINTER
	return Page.FIRE if index >= _catalog.first_chapter else Page.FIRST


func _page_grid(page: Page) -> GridContainer:
	return [_grid, _fire_grid, _duel_grid, _stunt_grid, _winter_grid][page]


func show_page(page: Page) -> void:
	(%Title as Label).text = {Page.DUELS: "Duels", Page.STUNTS: "Stunts"}.get(page, "Levels")
	for other: Page in Page.values():
		_page_grid(other).visible = other == page
	(%Left as Control).visible = page != Page.FIRST
	(%ToFire as Button).visible = page == Page.FIRST
	(%ToWinter as Button).visible = page != Page.WINTER
	(%Right as Control).visible = page != Page.DUELS and page != Page.STUNTS


func _card(index: int) -> LevelCard:
	var cards: Array[Node] = find_children("*", "LevelCard", true, false)
	return cards[index] as LevelCard


func _last_light_status(progress: PlayerProgress) -> String:
	var today: int = progress.best_run(DailyCourse.today())
	if today > 0:
		return "Today %d m" % today
	return "Best %d m" % progress.best_run() if progress.best_run() > 0 else "New track today"
