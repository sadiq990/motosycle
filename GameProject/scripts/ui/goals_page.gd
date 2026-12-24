class_name GoalsPage
extends Control
## All goals on one page, over the level list.

signal credits_requested

@onready var _grid: GridContainer = %Goals


func _ready() -> void:
	(%CloseGoals as Button).pressed.connect(hide)
	(%OpenCredits as Button).pressed.connect(credits_requested.emit)
	hide()


func setup(list: GoalList, progress: PlayerProgress, catalog: LevelCatalog) -> void:
	for goal: Goal in list.goals:
		var card := GoalCard.new()
		_grid.add_child(card)
		card.setup(goal, goal.progress_of(progress, catalog))
	(%GoalCount as Label).text = "%d of %d done. Each one is a point for the garage." % [
			list.reached(progress, catalog).size(), list.goals.size()]


func _unhandled_input(event: InputEvent) -> void:
	if visible and (event.is_action_pressed(&"ui_cancel") or event.is_action_pressed(&"ride_pause")):
		get_viewport().set_input_as_handled()
		hide()
