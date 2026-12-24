class_name Course
extends Node2D
## Everything placed on the ground: checkpoints, the finish, and obstacles.
## Progress is a distance check, so a bike that jumps over a marker still counts.

signal checkpoint_reached(number: int, total: int)
signal finish_reached

var _level: LevelData
var _terrain: Terrain
var _markers: Array[CourseMarker] = []
var _loose: Array[Node2D] = []
var _bridges: Array[FallingBridge] = []
var _flows: Array[LavaFlow] = []
var _bombs: Array[LavaBomb] = []
var _reached: int = 0
var _is_finished: bool = false


func build(level: LevelData, terrain: Terrain) -> void:
	_level = level
	_terrain = terrain
	for x: float in level.checkpoints:
		_markers.append(_add_marker(x, false))
	_add_marker(level.finish_x, true)
	for placement: ObstaclePlacement in level.obstacles:
		var obstacle: Node2D = _place(placement)
		if obstacle is RigidBody2D:
			_loose.append(obstacle)
	for place: Vector3 in level.bridges:
		var bridge := FallingBridge.new()
		bridge.length = place.y
		bridge.pace = place.z
		bridge.position = Vector2(place.x, terrain.height_at(place.x))
		_bridges.append(bridge)
		add_child(bridge)
	for place: Vector2 in level.vents:
		var vent := Vent.new()
		vent.strength = place.y
		vent.position = Vector2(place.x, terrain.height_at(place.x))
		add_child(vent)
	_add_hazards()
	for place: Vector2 in level.signs:
		var board := SpeedSign.new()
		board.speed = place.y
		board.position = Vector2(place.x, terrain.height_at(place.x))
		add_child(board)


func _add_hazards() -> void:
	for place: Vector3 in _level.hot_air:
		var air := HotAir.new()
		air.width = place.y
		air.lift = place.z
		air.position = Vector2(place.x, _terrain.height_at(place.x))
		add_child(air)
	for place: Vector3 in _level.flows:
		var flow := LavaFlow.new()
		flow.start_x = place.x
		flow.end_x = place.x + place.y
		flow.pace = place.z
		flow.terrain = _terrain
		_flows.append(flow)
		add_child(flow)
	for place: Vector2 in _level.bombs:
		var bomb := LavaBomb.new()
		bomb.lead = place.y
		bomb.position = Vector2(place.x, _terrain.height_at(place.x))
		_bombs.append(bomb)
		add_child(bomb)


## Moves whatever hunts the bike.
func advance_hazards(bike: Motorcycle, delta: float) -> void:
	for flow: LavaFlow in _flows:
		flow.advance(bike, delta)
	for bomb: LavaBomb in _bombs:
		bomb.advance(bike, delta)


## Takes the position of the rearmost wheel.
func update_progress(x: float) -> void:
	while _reached < _level.checkpoints.size() and x >= _level.checkpoints[_reached]:
		_markers[_reached].set_reached(true)
		_reached += 1
		checkpoint_reached.emit(_reached, _level.checkpoints.size())
	if not _is_finished and x >= _level.finish_x:
		_is_finished = true
		finish_reached.emit()


func reset_progress() -> void:
	_reached = 0
	_is_finished = false
	for marker: CourseMarker in _markers:
		marker.set_reached(false)


## Puts every loose obstacle back, so each attempt meets the same track.
func reset_obstacles() -> void:
	for bridge: FallingBridge in _bridges:
		bridge.reset()
	for flow: LavaFlow in _flows:
		flow.reset()
	for bomb: LavaBomb in _bombs:
		bomb.reset()
	for obstacle: Node2D in _loose:
		remove_child(obstacle)
		obstacle.queue_free()
	_loose.clear()
	for placement: ObstaclePlacement in _level.obstacles:
		var obstacle: Node2D = placement.scene.instantiate()
		if obstacle is RigidBody2D:
			_loose.append(_place(placement, obstacle))
		else:
			obstacle.free()


func has_checkpoint() -> bool:
	return _reached > 0


## Where the bike should appear: the last checkpoint, or the start.
func respawn_x() -> float:
	return _level.checkpoints[_reached - 1] if has_checkpoint() else _level.start_x


func _place(placement: ObstaclePlacement, obstacle: Node2D = null) -> Node2D:
	if obstacle == null:
		obstacle = placement.scene.instantiate()
	obstacle.position = Vector2(placement.x, _terrain.height_at(placement.x) - placement.lift)
	obstacle.rotation = _terrain.angle_at(placement.x)
	add_child(obstacle)
	return obstacle


func _add_marker(x: float, is_finish: bool) -> CourseMarker:
	var marker := CourseMarker.new()
	marker.is_finish = is_finish
	marker.position = Vector2(x, _terrain.height_at(x))
	add_child(marker)
	return marker
