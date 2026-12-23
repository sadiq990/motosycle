class_name BikeTuning
extends Resource
## Every number that defines how a motorcycle handles.
##
## Units: pixels, seconds, and Godot mass units. 86 px is about one metre.
## See GDD/PHYSICS_DESIGN.md for how the values were chosen.

@export_group("Mass")
@export var chassis_mass: float = 10.0
## Moment of inertia of the chassis and rider about the centre of mass.
@export var chassis_inertia: float = 20000.0
@export var wheel_mass: float = 1.2

@export_group("Suspension")
## Spring force per pixel of compression at the start of the travel.
@export var spring_stiffness: float = 480.0
## Extra stiffness at full compression, as a multiple of spring_stiffness.
@export var spring_progression: float = 1.5
@export var compression_damping: float = 60.0
@export var rebound_damping: float = 90.0

@export_group("Engine")
## Rear wheel torque at zero wheel speed.
@export var engine_torque: float = 270000.0
## Wheel speed in rad/s where the engine stops producing torque.
@export var max_wheel_speed: float = 38.0
## Seconds for the throttle to go from closed to open.
@export var throttle_rise_time: float = 0.08

@export_group("Brakes")
@export var rear_brake_torque: float = 150000.0
@export var front_brake_torque: float = 130000.0

@export_group("Lean")
## Pitch torque available while at least one wheel touches the ground.
@export var ground_lean_torque: float = 210000.0
## Pitch torque available while airborne.
@export var air_lean_torque: float = 300000.0
## Lean torque fades to zero as rotation approaches this speed (rad/s).
@export var max_lean_rotation: float = 5.5
## Seconds for the rider to move from neutral to full lean.
@export var lean_time: float = 0.12

@export_group("Air")
## Rotational drag while airborne, in 1/s. Zero conserves angular momentum.
@export var air_rotation_drag: float = 0.35
## Quadratic aerodynamic drag.
@export var aero_drag: float = 0.0012
