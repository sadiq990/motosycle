class_name RideEffects
extends Node2D
## Dust from the wheels, landings, and crashes. It reads the bike and never
## affects physics. Puffs live in a fixed pool, so a long ride costs no more
## than a short one, and share one texture, so they draw in one batch.

const POOL: int = 96
const TEXTURE_SIZE: int = 64
const ROLL_RATE: float = 40.0
const SPIN_RATE: float = 60.0
const MIN_SLIP: float = 40.0
const FULL_SLIP: float = 500.0
const FULL_SPEED: float = 900.0
const DRAG: float = 2.6
const SETTLE: float = 60.0
const DEFAULT_SURFACE: SurfaceType = preload("res://resources/surfaces/rock.tres")

@export var bike: Motorcycle

static var _texture: Texture2D

var _positions: PackedVector2Array = []
var _velocities: PackedVector2Array = []
var _colors: PackedColorArray = []
var _ages: PackedFloat32Array = []
var _lives: PackedFloat32Array = []
var _sizes: PackedFloat32Array = []
var _next: int = 0
var _debt: float = 0.0
## Separate from the global generator, so effects never change anything else.
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	# Puffs stay where they were made while the bike rides on.
	top_level = true
	global_transform = Transform2D.IDENTITY
	if _texture == null:
		_texture = _make_disc()
	_positions.resize(POOL)
	_velocities.resize(POOL)
	_colors.resize(POOL)
	_ages.resize(POOL)
	_lives.resize(POOL)
	_sizes.resize(POOL)
	bike.landed.connect(_on_landed)
	bike.crashed.connect(_on_crashed)


func _process(delta: float) -> void:
	_emit_from(bike.rear_wheel, delta)
	_emit_from(bike.front_wheel, delta)
	var slowing: float = exp(-DRAG * delta)
	for i: int in POOL:
		if _ages[i] >= _lives[i]:
			continue
		_ages[i] += delta
		_velocities[i] = _velocities[i] * slowing + Vector2(0.0, SETTLE * delta)
		_positions[i] += _velocities[i] * delta
	queue_redraw()


func _draw() -> void:
	for i: int in POOL:
		if _ages[i] >= _lives[i]:
			continue
		var progress: float = _ages[i] / _lives[i]
		var size: float = _sizes[i] * (0.45 + 0.55 * sqrt(progress))
		var color: Color = _colors[i]
		color.a = 0.75 * (1.0 - progress) * (1.0 - progress)
		draw_texture_rect(_texture,
				Rect2(_positions[i] - Vector2.ONE * size, Vector2.ONE * size * 2.0), false, color)


## A burst of paint color for a landed trick.
func celebrate(color: Color) -> void:
	for wheel: BikeWheel in [bike.rear_wheel, bike.front_wheel]:
		for i: int in 9:
			var velocity := Vector2.from_angle(_random.randf_range(-PI, 0.0)) \
					* _random.randf_range(90.0, 320.0) + wheel.linear_velocity * 0.5
			_puff(wheel.global_position + Vector2(0, 20), velocity, color,
					_random.randf_range(5.0, 11.0))


func active_count() -> int:
	var count: int = 0
	for i: int in POOL:
		if _ages[i] < _lives[i]:
			count += 1
	return count


func _emit_from(wheel: BikeWheel, delta: float) -> void:
	if not wheel.is_grounded:
		return
	var surface: SurfaceType = _surface_under(wheel)
	var slip: float = wheel.slip_speed()
	var spin: float = clampf((absf(slip) - MIN_SLIP) / (FULL_SLIP - MIN_SLIP), 0.0, 1.0)
	var roll: float = clampf(wheel.linear_velocity.length() / FULL_SPEED, 0.0, 1.0)
	_debt += surface.dust * (spin * SPIN_RATE + roll * roll * ROLL_RATE) * delta
	var forward: Vector2 = wheel.contact_normal.rotated(PI * 0.5)
	while _debt >= 1.0:
		_debt -= 1.0
		# A spinning tire throws dirt back; a locked one pushes it forward.
		var throw: Vector2 = -forward * signf(slip) * spin * _random.randf_range(60.0, 220.0)
		var rise: Vector2 = wheel.contact_normal * _random.randf_range(15.0, 60.0 + spin * 80.0)
		_puff(wheel.contact_point, throw + rise + wheel.linear_velocity * 0.12, surface.dust_color,
				_random.randf_range(7.0, 13.0 + spin * 8.0))


func _on_landed(impact_speed: float, _air_time: float) -> void:
	var strength: float = clampf(impact_speed / 600.0, 0.0, 1.0)
	for wheel: BikeWheel in [bike.rear_wheel, bike.front_wheel]:
		if wheel.is_grounded:
			_burst(wheel.contact_point, wheel.contact_normal, _surface_under(wheel),
					roundi(strength * 14.0), 80.0 + strength * 160.0)


func _on_crashed() -> void:
	var at: Vector2 = bike.chassis.to_global(RiderPose.head(bike.rider_lean))
	_burst(at, Vector2.UP, _surface_under(bike.rear_wheel), 18, 200.0)


func _burst(at: Vector2, normal: Vector2, surface: SurfaceType, count: int, speed: float) -> void:
	var along: Vector2 = normal.rotated(PI * 0.5)
	for i: int in roundi(count * lerpf(0.5, 1.0, surface.dust)):
		var velocity: Vector2 = (along * _random.randf_range(-1.0, 1.0)
				+ normal * _random.randf_range(0.05, 0.45)) * speed
		_puff(at, velocity, surface.dust_color, _random.randf_range(9.0, 20.0))


func _puff(at: Vector2, velocity: Vector2, color: Color, size: float) -> void:
	_positions[_next] = at
	_velocities[_next] = velocity
	_colors[_next] = color
	_ages[_next] = 0.0
	_lives[_next] = _random.randf_range(0.35, 0.8)
	_sizes[_next] = size
	_next = (_next + 1) % POOL


func _surface_under(wheel: BikeWheel) -> SurfaceType:
	var surface: SurfaceType = wheel.surface()
	return surface if surface else DEFAULT_SURFACE


static func _make_disc() -> Texture2D:
	var image: Image = Image.create_empty(TEXTURE_SIZE, TEXTURE_SIZE, false, Image.FORMAT_RGBA8)
	var middle: Vector2 = Vector2.ONE * (TEXTURE_SIZE - 1) * 0.5
	for y: int in TEXTURE_SIZE:
		for x: int in TEXTURE_SIZE:
			var edge: float = TEXTURE_SIZE * 0.5 - 1.0 - Vector2(x, y).distance_to(middle)
			image.set_pixel(x, y, Color(1, 1, 1, clampf(edge, 0.0, 1.0)))
	return ImageTexture.create_from_image(image)
