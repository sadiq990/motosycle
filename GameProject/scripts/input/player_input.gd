class_name PlayerInput
extends RefCounted
## Reads the input map. Touch controls will press the same actions, so nothing
## else in the game needs to know which device is in use.


func throttle() -> float:
	return Input.get_action_strength(&"ride_accelerate")


func brake() -> float:
	return Input.get_action_strength(&"ride_brake")


## -1 leans back, 1 leans forward.
func lean() -> float:
	return Input.get_axis(&"ride_lean_back", &"ride_lean_forward")
