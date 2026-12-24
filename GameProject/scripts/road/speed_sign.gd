class_name SpeedSign
extends Node2D
## A roadside board with the speed that the obstacle ahead asks for. The origin
## is on the ground.

const DARK := Color("14232a")
const PALE := Color("f0e9db")
const HEIGHT: float = 190.0
const BOARD := Vector2(104, 66)
const TEXT_SIZE: int = 40
const FONT: Font = preload("res://assets/fonts/Barlow-SemiBold.ttf")

## In px/s, like every speed in the game.
var speed: float = 600.0


func _draw() -> void:
	draw_line(Vector2.ZERO, Vector2(0, -HEIGHT + BOARD.y), DARK, 6.0, true)
	var board := Rect2(Vector2(-BOARD.x * 0.5, -HEIGHT), BOARD)
	draw_rect(board, DARK)
	draw_rect(board.grow(-5.0), PALE)
	draw_string(FONT, Vector2(board.position.x, -HEIGHT + 47.0), "%d+" % shown_speed(),
			HORIZONTAL_ALIGNMENT_CENTER, BOARD.x, TEXT_SIZE, DARK)


## Kilometres per hour, as on the speedometer.
func shown_speed() -> int:
	return ceili(speed / Hud.PIXELS_PER_METRE * 3.6)
