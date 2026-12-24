class_name BikeAudio
extends Node
## Engine, tire, and impact sounds driven by the bike. It never affects physics.

const GEARS: int = 4
## Share of the next gear's range to drop below before shifting back down.
const SHIFT_BACK: float = 0.12
const IDLE_PITCH: float = 0.62
const LOW_PITCH: float = 0.9
const TOP_PITCH: float = 1.9
const PITCH_RATE: float = 9.0
const VOLUME_RATE: float = 12.0
const SILENT_DB: float = -60.0

@export var bike: Motorcycle

var engine_pitch: float = 1.0

var _gear: int = 0
var _engine_level: float = 0.0
var _skid_level: float = 0.0
var _roll_level: float = 0.0

@onready var _engine: AudioStreamPlayer = $Engine
@onready var _skid: AudioStreamPlayer = $Skid
@onready var _roll: AudioStreamPlayer = $Roll
@onready var _land: AudioStreamPlayer = $Land
@onready var _crash: AudioStreamPlayer = $Crash


func _ready() -> void:
	for player: AudioStreamPlayer in [_engine, _skid, _roll]:
		player.volume_db = SILENT_DB
		player.play()
	bike.landed.connect(_on_landed)
	bike.crashed.connect(_crash.play)


func _process(delta: float) -> void:
	var blend: float = 1.0 - exp(-VOLUME_RATE * delta)
	var engine: float = 0.0 if bike.is_crashed else lerpf(0.3, 0.8, bike.throttle)
	_engine_level = lerpf(_engine_level, engine, blend)
	_engine.volume_db = _to_db(_engine_level)
	_engine.pitch_scale = lerpf(
			_engine.pitch_scale, _wanted_pitch(), 1.0 - exp(-PITCH_RATE * delta))

	var slip: float = 0.0
	var speed: float = 0.0
	var roughness: float = 0.0
	for wheel: BikeWheel in [bike.rear_wheel, bike.front_wheel]:
		if wheel.is_grounded:
			slip = maxf(slip, absf(wheel.slip_speed()))
			speed = maxf(speed, wheel.linear_velocity.length())
			var surface: SurfaceType = wheel.surface()
			roughness = maxf(roughness, surface.dust if surface else 0.5)
	_skid_level = lerpf(_skid_level, clampf((slip - 90.0) / 500.0, 0.0, 0.6), blend)
	_roll_level = lerpf(_roll_level, clampf(speed / 900.0, 0.0, 1.0) * roughness * 0.5, blend)
	_skid.volume_db = _to_db(_skid_level)
	_roll.volume_db = _to_db(_roll_level)


## The bike has one physical gear. Shifting exists only in the sound, because a
## single rising note for a whole ride is tiring.
func _wanted_pitch() -> float:
	var ratio: float = absf(bike.rear_wheel.angular_velocity) / bike.tuning.max_wheel_speed
	var position: float = clampf(ratio, 0.0, 0.999) * GEARS
	if position > _gear + 1.0 or position < _gear - SHIFT_BACK:
		_gear = clampi(floori(position), 0, GEARS - 1)
	var revs: float = clampf(position - _gear, 0.0, 1.0)
	var low: float = LOW_PITCH if _gear > 0 else IDLE_PITCH
	return lerpf(low, TOP_PITCH, revs) * engine_pitch


func _on_landed(impact_speed: float, _air_time: float) -> void:
	var strength: float = clampf(impact_speed / 600.0, 0.0, 1.0)
	_land.volume_db = _to_db(strength)
	_land.pitch_scale = lerpf(1.15, 0.9, strength)
	_land.play()


func _to_db(level: float) -> float:
	return maxf(linear_to_db(level), SILENT_DB)
