extends SceneTree
## Starts the bike at rest all along a level and reports every place where it
## neither gets away nor crashes. Run it after changing the shape of a level.
##
##   godot --headless --fixed-fps 60 --path GameProject \
##       --script res://tests/find_dead_ends.gd -- <level id> [spacing] [offset]

const TICKS: int = 240
const PATIENCE: int = 8 * TICKS
const RESCUE: int = 4 * TICKS
const ESCAPE: float = 500.0


func _initialize() -> void:
	await process_frame
	var arguments: PackedStringArray = OS.get_cmdline_user_args()
	var spacing: float = float(arguments[1]) if arguments.size() > 1 else 400.0
	var x: float = 100.0 + (float(arguments[2]) if arguments.size() > 2 else 0.0)
	var level: LevelData = load("res://levels/%s.tres" % arguments[0])
	var found: PackedStringArray = []
	while x < level.finish_x - ESCAPE:
		if not level.surface_at(x).is_deadly and await _is_dead_end(level, x):
			found.append("%.0f" % x)
		x += spacing
	print("DEAD ENDS %s: %s" % [arguments[0], "none" if found.is_empty() else ", ".join(found)])
	quit(0 if found.is_empty() else 1)


func _is_dead_end(level: LevelData, x: float) -> bool:
	var session: GameSession = load("res://scenes/main.tscn").instantiate()
	session.level = level
	session.settings_path = "user://dead_ends_%d.cfg" % OS.get_process_id()
	root.add_child(session)
	# Clear of the highest ground under the bike, so neither wheel starts below it.
	var top: float = INF
	for offset: int in range(-90, 100, 10):
		top = minf(top, session.terrain.height_at(x + offset))
	session.bike.position = Vector2(x, top - GameSession.SPAWN_CLEARANCE - 4.0)
	var pilot := Autopilot.new(session)
	pilot.target_speed = 550.0
	session.rider = pilot
	var ticks: int = 0
	while (ticks < PATIENCE + RESCUE * 2 and not session.bike.is_crashed
			and session.bike.chassis.global_position.x < x + ESCAPE):
		await physics_frame
		ticks += 1
		# A stuck person rocks the bike. Hold each lean for a while.
		if ticks == PATIENCE:
			session.rider = Rocker.new(1.0)
		elif ticks == PATIENCE + RESCUE:
			session.rider = Rocker.new(-1.0)
	if ticks >= PATIENCE:
		print("INFO %.0f needs rocking: ends at %.0f, crashed=%s, after %.1f s" % [x,
				session.bike.chassis.global_position.x, session.bike.is_crashed,
				float(ticks - PATIENCE) / TICKS])
	session.free()
	return ticks >= PATIENCE + RESCUE * 2


class Rocker:
	extends PlayerInput
	var _lean: float

	func _init(new_lean: float) -> void:
		_lean = new_lean

	func throttle() -> float:
		return 1.0

	func brake() -> float:
		return 0.0

	func lean() -> float:
		return _lean
