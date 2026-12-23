class_name LooseProp
extends RigidBody2D
## A movable obstacle. It clears away shortly after the bike first hits it, so
## pushed props can never pile up and trap the rider.

const BIKE_LAYER: int = 2
const CLEAR_DELAY: float = 1.0
const FADE_TIME: float = 0.25

var _is_hit: bool = false


func _ready() -> void:
	contact_monitor = true
	max_contacts_reported = 6
	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	var other: CollisionObject2D = body as CollisionObject2D
	if _is_hit or other == null or not other.collision_layer & BIKE_LAYER:
		return
	_is_hit = true
	var tween: Tween = create_tween()
	# Physics time keeps the result independent of the frame rate.
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_interval(CLEAR_DELAY)
	tween.tween_callback(_stop_colliding)
	tween.tween_property(self, "modulate:a", 0.0, FADE_TIME)
	tween.tween_callback(hide)


func _stop_colliding() -> void:
	collision_layer = 0
	collision_mask = 0
	freeze = true
