# Gameplay mechanics

Status: everything in this table is built.

| Mechanic | Behavior | Status |
|---|---|---|
| Accelerate | Rear wheel torque that fades out near top speed | P1 |
| Brake | Both wheels slow and then hold. Never reverses. | P1 |
| Lean, on the ground | Shifts pitch balance. Lifts or plants the front wheel. | P1 |
| Lean, in the air | Rotates the bike, up to a maximum speed | P1 |
| Hold a lean in the air | After 0.15 s the rider tucks in and the bike spins faster. The first flip takes about 0.8 s, each one after it about 0.3 s. | P9 |
| Catch | Letting go after a tuck turns the wheels to the ground ahead in about 0.3 s, from any angle. The risk is holding on for too long. | P9 |
| Let go of a lean | The rotation ends within about half a second | P7 |
| Wheelie | Leaning back under gas holds the front at about 35 degrees. It never loops out by itself. | P7 |
| Throttle in the air | Spinning up the rear wheel tips the nose up | P1 |
| Brake in the air | Stopping the wheels tips the nose down | P1 |
| Landing | Reported with impact speed and air time | P1 |
| Crash | The rider's head or torso touches solid ground | P1 |
| Water | A wheel touching water is a crash | P5 |
| Stuck bike | Lying still upside down for 0.8 s, or hanging on the frame under gas for 2 s, is a crash | P5 |
| Falling out | 900 px below the lowest ground counts as a crash | P1 |
| Restart | New bike at the start, clock at zero | P1 |
| Checkpoint | Counts when both wheels pass it. Returns the bike upright and at rest. | P2 |
| Finish | Both wheels past the line. The clock stops and the bike brakes. | P2 |
| Surfaces | Rock grips, gravel slips, ice slides | P2 |
| Tricks | Flips (500 times the number of turns squared), air over 0.9 s, and wheelies over 1 s (100 per second) earn style points. Turns are counted live in the air. | P9 |
| Trick rules | Points come 0.35 s after a landing without a crash. Tricks within 4 s multiply, up to five times. Points since a checkpoint are lost on returning to it. | P7 |
| Ghost | The fastest recorded ride of each level rides along. Checkpoints show the time ahead or behind. It can be turned off in the pause menu. | P7 |
| Long Road | A long track with checkpoints that runs from day through the night to dawn. The headlight comes on by itself. | P10 |
| Duel | A rival rides a recorded ride on their own track. The first across the finish wins. Riders pass through each other, and the rival does not wait after a crash. | P14 |
| Stunt parks | Six tracks ridden for points. Three falls end the run, and only a finished run counts. Each stretch of ground scores once, so turning back earns nothing. | P15 |
| Trampoline | Throws the bike at a fixed speed, and in a row exactly to the next one. A landing on it safely ends the jump, and points wait until the row is over. | P15 |
| Boost strip | Speeds a bike on the ground up to 980 px/s | P15 |
| Ring | 200 points for flying through, given after a safe landing | P15 |
| Last Light | A daily track ridden against fading light. No checkpoints to return to. | P8 |
| Garage | Three bikes, fourteen paints, and seven outfits, opened with points from medals, goals, beaten rivals, and stunt parks. Gold in every level and all goals are enough for everything. | P8, P12, P14, P15, P18 |
| Vent | Throws the bike up at a fixed speed. Keeps its forward speed. | P12 |
| Lava | Ends the ride on touch, like water | P12 |
| Lava flow | Breaks out 640 px behind the bike and follows at a steady pace. Touching it ends the ride. It cools at the end of its stretch. | P13 |
| Hot air | Carries part of the weight of the bike, so flights are longer | P13 |
| Falling rock | Lands on a marked place 1.5 s after the bike comes near. Speed up or hold back. | P13 |
| Thin ice | Breaks behind the rider like a bridge, with the grip of ice. Falling through ends the ride. | P16 |
| Avalanche | Breaks out 520 px behind the bike. It is up to a third faster on the way down and slower on the way up. | P16 |
| Wind | A steady push of 180 to 520 px/s² along a stretch, against the rider or with them | P16 |
| Steady help | After five falls in one place the balance help works all the time, not only after a lean. With it, holding the gas passed every measured section. Never in duels, stunt parks, or Last Light. | P17 |
| Stuck without falling | No progress for 6 s, even while rolling back and forth, offers the way back to the checkpoint | P16 |
| Goals | Twelve, worth one garage point each | P12 |
| Slow motion | About half a second after a crash. A retry ends it at once, and it costs no time on the clock. | P8 |
| Birds | Flocks cross the sky. Others feed beside the track and fly off when the bike comes near. They touch nothing. | P7 |
| Loose props | Logs and crates move, never crash the rider, and clear away one second after the bike hits them. Every respawn puts them back. | P2 |

## Techniques the physics should reward

- **Slope matching.** Land with both wheels at once and keep speed.
- **Front lift.** Lean back and accelerate to clear a ledge.
- **Seat the front.** Lean forward on a steep climb to avoid looping out.
- **Air trim.** Use throttle and brake for small corrections and lean for large ones.

## Timing rules

- The clock starts on the first accelerate or lean input.
- Air shorter than 0.15 s is a bump, not a jump.
