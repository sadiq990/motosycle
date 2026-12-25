class_name Rival
extends Resource
## A rider to race against, on a track of their own. The rival rides a recorded
## ride, so every attempt meets the same opponent and can learn from it.

## Names the rival in the progress file. Never change it after release.
@export var id: StringName = &""
@export var title: String = ""
## How this rider rides, in a few words.
@export var idea: String = ""
@export_group("Words")
@export var hello: String = ""
@export var after_losing: String = ""
@export var after_winning: String = ""
@export_group("Bike")
## A bike from the garage.
@export var bike: StringName = &"trail"
@export var paint: BikePaint
@export var gear: RiderGear
@export_group("Track")
@export var length: float = 36000.0
## 0 for the mildest speed pieces at the end of the track, 1 for the hardest.
@export_range(0.0, 1.0) var hardness: float = 0.0
## A speed piece after every gate, not after every second one.
@export var is_dense: bool = false
@export var has_volcano: bool = false
@export var sky: SkyPalette


func level_id() -> StringName:
	return StringName("duel_%s" % id)


## Written by tests/record_rivals.gd. Record again after any change to the track
## generator or to how bikes handle.
func ride_path() -> String:
	return "res://assets/rivals/%s.ghost" % id


func load_ride() -> GhostTrack:
	return GhostTrack.load_from(ride_path())
