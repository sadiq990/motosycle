# Gameplay mechanics

Status: **P1** is in the prototype. Later phases are planned.

| Mechanic | Behavior | Status |
|---|---|---|
| Accelerate | Rear wheel torque that fades out near top speed | P1 |
| Brake | Both wheels slow and then hold. Never reverses. | P1 |
| Lean, on the ground | Shifts pitch balance. Lifts or plants the front wheel. | P1 |
| Lean, in the air | Rotates the bike, up to a maximum speed | P1 |
| Throttle in the air | Spinning up the rear wheel tips the nose up | P1 |
| Brake in the air | Stopping the wheels tips the nose down | P1 |
| Landing | Reported with impact speed and air time | P1 |
| Crash | The rider's head or torso touches the ground | P1 |
| Falling out | 900 px below the lowest ground counts as a crash | P1 |
| Restart | New bike at the start, clock at zero | P1 |
| Checkpoint | Returns the bike upright and at rest | P2 |
| Finish | Both wheels past the line | P2 |
| Surfaces | Grip changes by ground type | P2 |

## Techniques the physics should reward

- **Slope matching.** Land with both wheels at once and keep speed.
- **Front lift.** Lean back and accelerate to clear a ledge.
- **Seat the front.** Lean forward on a steep climb to avoid looping out.
- **Air trim.** Use throttle and brake for small corrections and lean for large ones.

## Timing rules

- The clock starts on the first accelerate or lean input.
- Air shorter than 0.15 s is a bump, not a jump.
