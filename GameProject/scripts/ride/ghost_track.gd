class_name GhostTrack
extends RefCounted
## A recorded ride: where the bike was, 30 times a second, by the level clock.

const RATE: float = 30.0
## Numbers per sample: chassis x, y, angle; rear axle x, y; front axle x, y; lean.
const FIELDS: int = 8
const MAX_SECONDS: float = 300.0
const MAGIC: int = 0x47525431
## Farther than this between two samples is a return to a checkpoint.
const JUMP: float = 200.0

## Time at the finish line. Zero while the ride is not complete.
var finish_time: float = 0.0

var _samples: PackedFloat32Array = []


func clear() -> void:
	_samples.clear()
	finish_time = 0.0


func sample_count() -> int:
	return floori(_samples.size() / float(FIELDS))


## Call every tick. It keeps only as many samples as the rate asks for.
func record(seconds: float, bike: Motorcycle) -> void:
	if seconds > MAX_SECONDS:
		return
	while sample_count() <= seconds * RATE:
		_samples.append_array([
				bike.chassis.global_position.x, bike.chassis.global_position.y,
				bike.chassis.global_rotation,
				bike.rear_wheel.global_position.x, bike.rear_wheel.global_position.y,
				bike.front_wheel.global_position.x, bike.front_wheel.global_position.y,
				bike.rider_lean])


## False for rides too long to be worth keeping.
func is_complete() -> bool:
	return finish_time > 0.0 and finish_time <= MAX_SECONDS and sample_count() > 1


## One set of FIELDS numbers for this moment, between the two nearest samples.
func at(seconds: float) -> PackedFloat32Array:
	var place: float = clampf(seconds * RATE, 0.0, sample_count() - 1.0)
	var first: int = floori(place)
	var a: PackedFloat32Array = _samples.slice(first * FIELDS, (first + 1) * FIELDS)
	if first + 1 >= sample_count():
		return a
	var b: PackedFloat32Array = _samples.slice((first + 1) * FIELDS, (first + 2) * FIELDS)
	if absf(a[0] - b[0]) > JUMP:
		return a
	var weight: float = place - first
	for i: int in FIELDS:
		a[i] = lerp_angle(a[i], b[i], weight) if i == 2 else lerpf(a[i], b[i], weight)
	return a


## When the whole bike first passed this distance, or -1 if it never did.
func time_at(x: float) -> float:
	for i: int in sample_count():
		if minf(_samples[i * FIELDS + 3], _samples[i * FIELDS + 5]) >= x:
			return i / RATE
	return -1.0


func save(path: String) -> void:
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var fresh: String = path + ".new"
	var file := FileAccess.open(fresh, FileAccess.WRITE)
	if file == null:
		push_warning("The ghost was not saved: %s" % error_string(FileAccess.get_open_error()))
		return
	file.store_32(MAGIC)
	file.store_float(finish_time)
	file.store_32(_samples.size())
	file.store_buffer(_samples.to_byte_array())
	file.close()
	DirAccess.rename_absolute(fresh, path)


## Null if there is no file or it is damaged.
static func load_from(path: String) -> GhostTrack:
	if not FileAccess.file_exists(path):
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null or file.get_length() < 12 or file.get_32() != MAGIC:
		return null
	var track := GhostTrack.new()
	track.finish_time = file.get_float()
	var size: int = file.get_32()
	if size % FIELDS != 0 or file.get_length() != 12 + size * 4:
		return null
	track._samples = file.get_buffer(size * 4).to_float32_array()
	for value: float in track._samples:
		if not is_finite(value):
			return null
	return track if is_finite(track.finish_time) and track.is_complete() else null
