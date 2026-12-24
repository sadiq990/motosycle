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
## Pitch torque for leaning back while a wheel touches the ground.
@export var ground_lean_back_torque: float = 420000.0
## The same for leaning forward. Much more would lift the driven rear wheel.
@export var ground_lean_forward_torque: float = 210000.0
## Pitch torque available while airborne.
@export var air_lean_torque: float = 600000.0
## A lean held in the air for this many seconds starts to spin faster, so taps
## stay precise and holds make flips.
@export var tuck_delay: float = 0.15
## Air torque and top rotation speed at a full tuck, as multiples.
@export var tuck_boost: float = 4.0
## Extra torque for stopping a rotation, as a multiple, when leaning against it.
@export var counter_lean_boost: float = 1.6
## Leaning back and the engine stop lifting the front once the bike is this far
## nose-up from the ground, in radians. It keeps a wheelie from looping out.
@export var wheelie_limit: float = 0.7
## Rotational drag, in 1/s, while only the rear wheel touches the ground.
@export var wheelie_damping: float = 5.0
## Lean torque fades to zero as rotation approaches this speed (rad/s).
@export var max_lean_rotation: float = 7.0
## Seconds for the rider to move from neutral to full lean.
@export var lean_time: float = 0.12

@export_group("Air")
## Rotational drag while airborne, in 1/s. Zero conserves angular momentum.
@export var air_rotation_drag: float = 0.35
## Extra rotational drag, in 1/s, just after the rider stops leaning in the air.
## It ends the rotation soon after the player lets go.
@export var air_settle_drag: float = 9.0
## Seconds after the last lean that the rider still steadies the bike, in the
## air and in a wheelie. A player who only holds the gas gets no such help.
@export var balance_time: float = 0.8
## How firmly the rider catches the bike after letting go of a tuck, in 1/s. The
## catch turns the wheels to the ground ahead and takes about 3 divided by this.
@export var catch_rate: float = 11.0
## In a jump too short for a flip the lean sets the angle instead of a spin: this
## far from the slope of the landing, in radians, at full lean.
@export var hop_angle: float = 0.4
## How firmly the bike takes that angle, in 1/s.
@export var hop_rate: float = 9.0
## The brake and a forward lean stop lifting the rear once the bike is this far
## nose-down from the ground, in radians. It keeps a descent from ending over the bars.
@export var stoppie_limit: float = 0.35
## Rotational drag, in 1/s, while only the front wheel touches the ground.
@export var stoppie_damping: float = 8.0
## Quadratic aerodynamic drag.
@export var aero_drag: float = 0.0012
