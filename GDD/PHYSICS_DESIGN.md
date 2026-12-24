# Physics design

## Options considered

| Approach | Strength | Weakness | Verdict |
|---|---|---|---|
| `CharacterBody2D` | Easy control | No mass, torque, or momentum. Balance would be faked. | Rejected |
| One body with `RayCast2D` wheels | Very stable, simple | A ray sees the ground only along its line, so ledges and bumps hit wrong. Tire friction must be written by hand. | Rejected |
| Wheels on `PinJoint2D` | Trivial setup | No suspension | Rejected |
| `DampedSpringJoint2D` | Built-in spring | Linear spring, one damping value, and it does not guide the wheel along a line | Rejected |
| Fully custom solver | Total control | Collision, friction, and stacking all to be rebuilt and debugged | Not needed yet |
| **Rigid wheels, `GrooveJoint2D`, custom forces** | Real wheel contact and friction. We own the spring, damper, engine, and brake. | Depends on joint stability | **Chosen** |

This comparison is reasoning from how each tool works. Only the chosen approach was built and measured.

## Model

Three rigid bodies: chassis with rider, rear wheel, front wheel.

- A `GrooveJoint2D` per wheel keeps the axle on its suspension line and gives hard stops at both ends. The front line is raked 18 degrees and the rear leans 8 degrees the other way.
- Everything else is a force or torque applied each physics tick. Drive, brake, and suspension always act on two bodies in equal and opposite pairs, so they cannot create momentum from nothing.
- Nothing sets rotation or position directly.

Positive torque is clockwise on screen, so a wheel rolling right has positive spin and a nose-up chassis has negative rotation.

### Suspension

With `x` the compression, `L` the travel, and `v` the extension speed:

```
F = k * x * (1 + p * x / L) - c * v
```

`c` is `rebound_damping` when extending and `compression_damping` when compressing.

### Engine

```
T = engine_torque * throttle * (1 - (w / max_wheel_speed)^2)
```

The rear wheel gets `T` and the chassis gets `-T`. This one rule produces wheelies on the ground and nose-up pitch in the air.

### Brakes

A proportional-integral hold on wheel spin relative to the chassis, limited to the brake's maximum torque. The integral part remembers the load it is holding.

### Lean

A torque on the chassis, stronger in the air, fading to zero as rotation nears `max_lean_rotation`. **This is the one deliberate cheat.** A real rider in the air can only borrow rotation, not create it. The game needs direct control, so lean adds angular momentum.

The other bikes change mass, inertia, engine, and springs only. Their numbers are in `resources/bike/garage.tres`.

Nine rules make that control precise:

- **Tuck.** A full lean held for `tuck_delay` in the air ramps up to `tuck_boost` times the torque and top rotation. Taps stay small and holds make flips.
- **Catch.** Letting go of a tuck starts a critically damped turn to the nearest upright position, matched to the slope ahead. At three turns a second nobody could time a landing by hand, so the skill is when to let go, not at which angle.
- **Hop or jump.** The bike follows its own fall 0.75 s ahead. If the ground is nearer than that at takeoff, the jump is a hop: there is no tuck, and the lean chooses an angle up to `hop_angle` from the slope of the landing.
- **Correction or flip.** Only a lean away from level can start a tuck. A lean that brings the bike back to level stays gentle however long it is held.
- **Rescue.** A lean against a tilt of more than 0.7 rad in the air brings the bike to level and holds it there, for example above a wall.
- **Letting go.** For `balance_time` after the last lean, `air_settle_drag` stops the rotation.
- **Counter lean.** Leaning against the rotation gets up to `counter_lean_boost` times the torque.
- **Wheelie limit.** On the rear wheel alone, lean and engine torque fade out near `wheelie_limit`, within `balance_time` of the last lean.
- **Stoppie limit.** On the front wheel alone, the front brake and a forward lean fade out near `stoppie_limit`.

The help depends on the player leaning. An earlier version always steadied the bike, and then four levels could be finished by holding only the gas.

## Parameters

All in `GameProject/resources/bike/trail_bike.tres`, with defaults in `bike_tuning.gd`. Units are pixels and seconds; 86 px is about one metre.

| Parameter | Value | Raise it to |
|---|---|---|
| `chassis_mass` | 10 | Feel heavier against its wheels |
| `chassis_inertia` | 20000 | Rotate more slowly |
| `wheel_mass` | 1.2 | Get stronger air trim from throttle |
| `spring_stiffness` | 480 | Ride higher and firmer |
| `spring_progression` | 1.5 | Resist bottoming out |
| `compression_damping` | 60 | Soften landings, at the cost of harsher bumps |
| `rebound_damping` | 90 | Bounce less |
| `engine_torque` | 270000 | Accelerate harder and wheelie more |
| `max_wheel_speed` | 38 rad/s | Raise top speed |
| `rear_brake_torque` | 150000 | Stop sooner, skid sooner |
| `front_brake_torque` | 130000 | Stop sooner, dive more |
| `ground_lean_back_torque` | 420000 | Lift the front more easily |
| `ground_lean_forward_torque` | 210000 | Press the front down harder. Too much lifts the driven wheel and costs speed. |
| `air_lean_torque` | 600000 | Turn faster in the air |
| `max_lean_rotation` | 7 rad/s | Allow faster rotation |
| `tuck_delay`, `tuck_boost` | 0.15 s, 4 | Flip later, flip faster |
| `counter_lean_boost` | 1.6 | Stop a rotation sooner by leaning against it |
| `air_settle_drag` | 9 | Stop sooner after letting go |
| `catch_rate` | 11 | Catch the bike faster after a flip |
| `hop_angle`, `hop_rate` | 0.4 rad, 9 | Tilt farther in a short hop, and sooner |
| `stoppie_limit`, `stoppie_damping` | 0.35 rad, 8 | Raise the rear higher under braking, and lower it more slowly |
| `balance_time` | 0.8 s | Get help for longer after a lean |
| `wheelie_limit`, `wheelie_damping` | 0.7 rad, 5 | Hold higher wheelies, move more slowly in them |
| `air_rotation_drag` | 0.35 | Settle sooner in the air |

World gravity is 1100 px/s². Tire friction is 1.3. Godot uses the lower of tire and ground friction.

| Surface | Friction | Speed after 1 s of throttle |
|---|---|---|
| Rock | 1.2 | 591 px/s |
| Gravel | 0.6 | 483 px/s |
| Ice | 0.2 | 123 px/s |

## Measured behavior

| Quantity | Result |
|---|---|
| Resting sag | 22% rear, 20% front |
| Speed after 1 s and 3 s of throttle | 593 and 968 px/s (about 25 and 41 km/h) |
| Largest wheelie under throttle alone | 7 degrees |
| Braking distance after 2 s of throttle | 629 px |
| Creep on a 19 degree slope, brake held 2 s | 0.02 px |
| Angular momentum drift in the air | Below 0.1% of the wheel's share |
| Largest joint error in a 1,420 px fall at 900 px/s | 3.1 px |

## What tuning taught us

- **Brake creep.** The first brake cancelled only the spin seen in the current tick. Friction re-spun the wheel each tick, and the bike slid 31 px in 2 s. Remembering the held torque fixed it.
- **Rocking after a stop.** This looked like a brake fault, but it was the same at every brake gain. With both wheels locked the bike pitches about its contact patches, which raises its effective inertia and leaves the suspension underdamped. Raising damping from 38/56 to 60/90 cut the residual motion from 11.0 to 3.4 px/s. A 300 px drop still uses 38 of the 40 px of travel.

- **Trapped by props.** Riding at a steady speed never showed it, but starting from a checkpoint did: the bike pushed a log and crates across the ice until they wedged it on the next ramp. Tests now finish the track from every checkpoint and at low speed.
- **Joint limits on the thrown rider.** The angle limits built into `PinJoint2D` added energy until limbs flew off. `RiderRagdoll` uses damped springs instead. 99 crashes across the track gave at most 1.6 px of limb stretch and no joint below the ground.
- **Help that punished.** Faster flips turned every correction on a descent into a flip. Riders who balanced crashed more often than one who only held the gas. The test riders of that time reacted at once, so no test showed it. `HumanRider` sees late, presses fully, and holds too long.
- **A sharp foot takes the speed.** The first walls met level ground at a corner. The bike lost more than half its speed there and tipped over backwards. All eight speeds from the board to 220 px/s above it failed for five simple ways of riding, while the autopilot passed. Every speed piece is now ridden by `HumanRider` too.
- **Obstacle shapes must be convex.** A ramp drawn with a hollow curve gave Godot invalid collision and tore an axle 141 px off its line. Build curved ramps from terrain points instead.

## Known limits

- Speed pieces, measured with all three bikes: a gravel wall of slope 1.6 with a round foot needs about 460 px/s at 270 px high, 570 at 320, 690 at 370, and 770 at 400. A ravine needs about 600 px/s at 250 px wide, 700 at 350, and 800 at 420. On rock the same wall needs hardly any speed, because the tires can climb it.
- A full flip with a safe catch needs about 1.1 s in the air. The mega ramps of Last Light and the two jumps at the end of Open Air are long enough. Most other jumps in the levels are not.
- Handling was tuned against numbers and an autopilot. It still needs a human verdict.
