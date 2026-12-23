class_name GroundBirds
extends Node2D
## Small groups of birds that feed beside the track and fly off when the bike
## comes close. Decoration only: they touch nothing and change nothing.

const SPACING: float = 1500.0
## Steeper ground than this looks wrong under a standing bird.
const MAX_SLOPE: float = 0.12
const SCARE_DISTANCE: float = 430.0
const SIZE: float = 15.0
## Seconds until a bird that took off is gone from view.
const FLIGHT_TIME: float = 5.0
const VIEW: float = 1500.0
const COLOR := Color("22363e")

var bike: Motorcycle

var _homes: PackedVector2Array = []
## Seconds since takeoff. Negative while the bird still waits its turn, and
## not a number while it feeds.
var _flown: PackedFloat32Array = []
var _time: float = 0.0


func build(level: LevelData, terrain: Terrain) -> void:
	# The same birds every time, because the place decides them.
	var random := RandomNumberGenerator.new()
	random.seed = hash(level.id)
	var x: float = level.start_x + 1100.0
	while x < level.finish_x - 300.0:
		if _is_good_place(level, terrain, x):
			for i: int in random.randi_range(3, 5):
				var spot: float = x + (i - 2) * 34.0 + random.randf_range(-9.0, 9.0)
				_homes.append(Vector2(spot, terrain.height_at(spot)))
			x += SPACING * random.randf_range(0.8, 1.4)
		else:
			x += 60.0
	_flown.resize(_homes.size())
	reset()


## Brings every bird back, for a new attempt.
func reset() -> void:
	_flown.fill(NAN)


func count() -> int:
	return _homes.size()


func flying_count() -> int:
	var flying: int = 0
	for time: float in _flown:
		if not is_nan(time):
			flying += 1
	return flying


func _is_good_place(level: LevelData, terrain: Terrain, x: float) -> bool:
	for spot: float in [x - 80.0, x, x + 80.0]:
		if absf(terrain.angle_at(spot)) > MAX_SLOPE or level.surface_at(spot).is_deadly:
			return false
	for checkpoint: float in level.checkpoints:
		if absf(checkpoint - x) < 260.0:
			return false
	for obstacle: ObstaclePlacement in level.obstacles:
		if absf(obstacle.x - x) < 260.0:
			return false
	return true


func _process(delta: float) -> void:
	_time += delta
	if not is_instance_valid(bike):
		return
	var rider: Vector2 = bike.chassis.global_position
	for i: int in _homes.size():
		if not is_nan(_flown[i]):
			_flown[i] += delta
		elif absf(_homes[i].x - rider.x) < SCARE_DISTANCE and bike.chassis.linear_velocity.length() > 60.0:
			# One after another, not all at once.
			_flown[i] = -0.07 * (i % 5)
	queue_redraw()


func _draw() -> void:
	if not is_instance_valid(bike):
		return
	var view: float = bike.chassis.global_position.x
	for i: int in _homes.size():
		if absf(_homes[i].x - view) > VIEW or _flown[i] > FLIGHT_TIME:
			continue
		var facing: float = 1.0 if i % 3 else -1.0
		if is_nan(_flown[i]) or _flown[i] < 0.0:
			var peck: float = smoothstep(0.55, 0.9, sin(_time * 1.7 + i * 2.1)) * (
					0.75 + 0.25 * sin(_time * 14.0))
			BirdFigure.draw_standing(self, _homes[i], SIZE, peck, facing, COLOR)
		else:
			_draw_escape(i)


## Up and away from the bike, quickly at first.
func _draw_escape(i: int) -> void:
	var time: float = _flown[i]
	var speed := Vector2(330.0 + (i * 53) % 130, -(230.0 + (i * 37) % 120))
	var at: Vector2 = _homes[i] + Vector2(0, -SIZE * 0.6) + speed * time
	at.y += sin(time * 5.0 + i) * 7.0
	var color := Color(COLOR, clampf((FLIGHT_TIME - time) / 1.2, 0.0, 1.0))
	BirdFigure.draw_flying(self, at, SIZE * 1.25, sin(time * 24.0 + i), 1.0, color)
