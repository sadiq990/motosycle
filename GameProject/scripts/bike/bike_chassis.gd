class_name BikeChassis
extends RigidBody2D
## Frame and rider. Its origin is the centre of mass.
## Reports when a rider shape, rather than the frame, touches the ground.

signal rider_hit

const MAX_CONTACTS: int = 8

@export var rider_shapes: Array[CollisionShape2D] = []

var _rider_shape_indices: PackedInt32Array = []


func setup(tuning: BikeTuning) -> void:
	mass = tuning.chassis_mass
	inertia = tuning.chassis_inertia
	center_of_mass_mode = RigidBody2D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector2.ZERO
	can_sleep = false
	contact_monitor = true
	max_contacts_reported = MAX_CONTACTS
	for owner_id: int in get_shape_owners():
		if shape_owner_get_owner(owner_id) in rider_shapes:
			_rider_shape_indices.append(shape_owner_get_shape_index(owner_id, 0))


func _integrate_forces(state: PhysicsDirectBodyState2D) -> void:
	for i: int in state.get_contact_count():
		if state.get_contact_local_shape(i) in _rider_shape_indices:
			rider_hit.emit()
			return
