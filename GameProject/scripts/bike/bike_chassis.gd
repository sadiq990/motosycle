class_name BikeChassis
extends RigidBody2D
## Frame and rider. Its origin is the centre of mass.
## Reports when the rider, rather than the frame, touches something solid.

signal rider_hit

const MAX_CONTACTS: int = 8
## Loose props are on another layer, so bumping one is not a crash.
const SOLID_LAYER: int = 1

@export var torso: CollisionShape2D
@export var head: CollisionShape2D

var _rider_shape_indices: PackedInt32Array = []
var _posed_lean: float = 0.0


func setup(tuning: BikeTuning) -> void:
	mass = tuning.chassis_mass
	inertia = tuning.chassis_inertia
	center_of_mass_mode = RigidBody2D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector2.ZERO
	can_sleep = false
	contact_monitor = true
	max_contacts_reported = MAX_CONTACTS
	for owner_id: int in get_shape_owners():
		if shape_owner_get_owner(owner_id) in [torso, head]:
			_rider_shape_indices.append(shape_owner_get_shape_index(owner_id, 0))


## Moves the rider's hit shapes to match the drawn rider.
func pose_rider(lean: float) -> void:
	if lean == _posed_lean:
		return
	_posed_lean = lean
	var hip: Vector2 = RiderPose.hip(lean)
	var shoulder: Vector2 = RiderPose.shoulder(lean)
	torso.position = (hip + shoulder) * 0.5
	torso.rotation = (shoulder - hip).angle() + PI * 0.5
	head.position = RiderPose.head(lean)


## Call when the rider leaves the bike.
func remove_rider_shapes() -> void:
	torso.set_deferred(&"disabled", true)
	head.set_deferred(&"disabled", true)


func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	for i: int in state.get_contact_count():
		var other: CollisionObject2D = state.get_contact_collider_object(i) as CollisionObject2D
		if other == null or not other.collision_layer & SOLID_LAYER:
			continue
		if state.get_contact_local_shape(i) in _rider_shape_indices:
			rider_hit.emit()
			return
