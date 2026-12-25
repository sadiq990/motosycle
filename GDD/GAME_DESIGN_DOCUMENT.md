# Gravity Rush: Game Design Document

Version 0.1, 2026-12-23. "Gravity Rush" is a working title and must change before release: Sony publishes a game series with the same name.

## 1. Vision

A short-session motorcycle trials game for iPhone. The player has four inputs and one problem: keep the bike balanced while the ground tries to take it away. Every crash is the player's fault, and the next attempt starts immediately.

**Pillars**

1. **The bike is honest.** Motion comes from simulated forces. The same input in the same situation gives the same result.
2. **Retry is free.** Under a quarter of a second from crash to riding again, with no menu in between.
3. **Small levels, deep lines.** A level takes 20 to 60 seconds. Finishing is the first goal; a clean, fast line is the lasting one.
4. **Quiet confidence.** Few colors, strong silhouettes, no clutter.

**Audience:** players who enjoy skill games in sessions of two to ten minutes.

## 2. Core loop

Read the terrain, ride, crash or finish, understand why, retry.

- Second to second: throttle against balance.
- Minute to minute: learn one obstacle, then link it to the next.
- Session to session: unlock levels, improve medals, beat a personal best ghost, open bikes and paints.
- Day to day: one new Last Light track for everyone.

## 3. Controls

| Action | Touch | Keyboard |
|---|---|---|
| Accelerate | Right thumb, outer pad | Up / W |
| Brake | Right thumb, inner pad | Down / S |
| Lean back | Left thumb, outer pad | Left / A |
| Lean forward | Left thumb, inner pad | Right / D |
| Back to checkpoint | Crash panel | Space / Enter |
| Restart | Top corner button | R |
| Pause and settings | Top corner button | Esc / P |

Each pad reacts to a much larger area than it shows, and a thumb can slide to the pad beside it. A thumb held through a crash works again right after the retry.

Lean changes balance on the ground and rotation in the air. The brake never becomes reverse. If a tester gets stuck without having crashed, the level is wrong, or restart is too hard to reach.

## 4. Motorcycle

Three bikes: Trail (all-round), Hopper (light, turns quickly in the air), and Hauler (heavy, faster at the top). They share wheels, frame, and hit shapes, so every track fits every bike. Behavior is specified in [GAMEPLAY_MECHANICS.md](GAMEPLAY_MECHANICS.md) and [PHYSICS_DESIGN.md](PHYSICS_DESIGN.md). Bikes and paints open with medal points: one for bronze, two for silver, three for gold. Hauler can be about a second faster on a level, so it opens late. Money never opens a bike.

## 5. Level structure

Each level has one idea and four beats: introduce it safely, develop it, combine it, then test it. Tracks run left to right, with a start, zero to three checkpoints, and a finish.

| # | Working name | New idea |
|---|---|---|
| 1 | First Light | Throttle and brake on rolling ground |
| 2 | Long Shadow | Leaning on a climb |
| 3 | Open Air | First jump, matching the landing slope |
| 4 | Loose Stone | Low-grip ground |
| 5 | Washboard | Repeated bumps and suspension rhythm |
| 6 | Steps | Lifting the front wheel onto ledges |
| 7 | The Gap | Speed control before a required jump |
| 8 | Backbone | Balancing over narrow crests |
| 9 | Drop Line | Steep descents and brake control |
| 10 | Ridge Run | All of the above |

The fire chapter opens after five levels, so nobody has to beat Ridge Run to see it:

| # | Name | New idea | What goes wrong without the skill | Gold | Silver | Bronze |
|---|---|---|---|---|---|---|
| 11 | Ember Field | Vents throw the bike | Too slow falls into the lava | 45 | 55 | 76 |
| 12 | Outrun | Lava follows at a steady pace | Stopping ends the ride | 48.5 | 60 | 82 |
| 13 | Hot Air | Long flights over hot lakes | Too slow, or a tilted landing | 49.5 | 61 | 83 |
| 14 | Fire Rain | Rocks fall on marked places | A steady middle speed is always hit | 50 | 62 | 84 |
| 15 | The Crater | All of them | All of these | 60 | 74 | 100 |

The winter chapter opens after eight levels. Fire punishes stopping. Winter takes away control: ice ignores gas and brake, wind changes every jump, and an avalanche moves with the slope.

| # | Level | Idea | What goes wrong without the skill | Gold | Silver | Bronze |
|---|---|---|---|---|---|---|
| 16 | First Snow | Ice hills need speed from below | The bike slides back down | 48.5 | 60 | 82 |
| 17 | Thin Ice | Ice on a lake breaks behind the rider | Too slow at the edge cannot be made good on the ice | 48 | 60 | 81 |
| 18 | Headwind | Wind along the track, against or with the rider | The speed that was right in calm air falls short | 53 | 66 | 89 |
| 19 | Avalanche | Snow that gains downhill and loses uphill | A careful descent is caught | 59.5 | 74 | 100 |
| 20 | White Peak | All of them, under northern lights | All of these | 60 | 74 | 101 |

How the idea is enforced in the first ten, and the medal times in seconds:

| # | What goes wrong without the skill | Gold | Silver | Bronze |
|---|---|---|---|---|
| 1 | Nothing. Holding the gas finishes it. | 16.5 | 20.5 | 28 |
| 2 | Full gas without leaning tips the bike over backwards | 22.5 | 28 | 38 |
| 3 | Bad landings cost time, but rarely the ride | 25.5 | 32 | 43.5 |
| 4 | Ice leaves no room to brake before sharp crests | 27 | 34 | 46 |
| 5 | Bumps add up until the bike is thrown | 33 | 41 | 56 |
| 6 | Steps up to 40 px throw a bike that hits them flat out | 30 | 37.5 | 51 |
| 7 | Too slow falls short, too fast flies over the island | 30 | 37.5 | 51 |
| 8 | Speed launches the bike off each crest into the next. Slow and steady wins. | 34.5 | 43 | 58.5 |
| 9 | Every descent ends in something that punishes speed | 27.5 | 34.5 | 47 |
| 10 | All of these | 34.5 | 43 | 58.5 |

Gold is 7 percent slower than the ride of the test autopilot, and 12 percent slower on The Gap, where few speeds work. Silver allows 25 percent more than gold and bronze 70 percent more. These are starting values: people should ride the levels before the times are final.

## 6. Difficulty and progression

- The game opens with a title: the player's own bike rides behind it, from day into night. One tap on Play starts First Light for a new player, the next level later, and a long road once all levels are done.
- Lessons in First Light and Long Shadow stay on screen until the player has held the right control for half a second. They never stop the ride.
- A crash says why it happened, in one line, when the cause is clear.
- After five falls between the same two checkpoints the rider steadies the bike until the next one. The game says so, and the ride does not count as clean.
- The shape of the first ten levels stays. On 2026-12-25 a simulated rider with slow, clumsy reactions passed at least half of all tries in every section, and most failures came from arriving too slowly. So the game explains speed instead of removing walls.
- Levels 1 to 3 should be finished by nearly every new player within five attempts.
- Difficulty rises in a sawtooth: each new idea starts easier than the previous level ended.
- Finishing a level unlocks the next. After ten crashes on an unfinished level, the game offers to skip it. A skipped level opens the next one and comes back at the end of the list.
- Medals (bronze, silver, gold) come from time. Targets come from measured runs, not guesses.

## 7. Crash, checkpoint, restart

- A crash happens when the rider's head or torso touches solid ground, a wheel touches water, or the bike falls out of the level. Touching the frame is not a crash, and neither is being hit by a loose prop.
- A bike that can no longer ride on also counts: lying still on its back for 0.8 s, or hanging on its frame under full gas for 2 s.
- On a crash the controls cut, the bike keeps its momentum, and a restart prompt appears.
- Checkpoints store position only. The bike returns upright and at rest.
- Restarting from a checkpoint keeps the clock running, including time spent crashed. A full restart resets it.

## 8. Completion and scoring

Both wheels past the finish while not crashed completes the level. The score is time. Tricks earn a separate style score and no time bonus, so medals still depend on time alone. Finishing without a checkpoint restart is called out on the result panel and saved.

### Last Light

One long track, laid out from the date, so everyone rides the same one that day. The ride starts with 16 seconds of light. Gates bring light back, but less the farther the ride goes, and tricks bring one second for every 250 points. A crash or darkness ends the ride. The score is distance, with style points beside it. Mega ramps give room for one to three flips, and a double flip is worth 8 seconds of light, so greed is the way to go far.

The sky is the clock: it goes from day through dusk to night with the light that is left. The numbers were set with crash-free test riders, who lasted 60 to 110 seconds and got 400 to 900 m, farther when they rode faster.

### Long Road

Numbered roads without end. Road 1 is about 800 m and each later one is about 115 m longer, up to about 1700 m. They have checkpoints, medals, and a ghost like the levels, and finishing one opens the next. Road medals give no points for the garage.

Distance is the clock: day, sunset, moonrise, deep night, and dawn at the finish. Darkness is a reward here and never ends the ride. In Last Light it is the threat.

### Duels

Medals compare the player with a number. A rival is somebody to chase. Six riders wait in order, each with a track of 370 to 660 m, a bike, and a way of riding:

| Rival | Bike | Average speed | Track |
|---|---|---|---|
| Mira | Trail | 470 px/s | Mild, dawn |
| Otto | Hauler | 530 px/s | Mild, day |
| Wren | Hopper | 570 px/s | Speed pieces after every gate |
| Cinder | Trail | 600 px/s | Volcano |
| Sable | Hauler | 650 px/s | Night |
| Vale | Trail | 700 px/s | Volcano and the hardest pieces |

A rival rides the same recorded ride each time. That is fair, because nobody speeds up when the player leads, and it lets the player learn where a rival is slow. Riders pass through each other: a race decided by a push would not be about riding. The rival does not wait after a crash, so checkpoints cost only time, and a duel can be won with a retry.

The first rival opens after three levels. A win opens the next and is worth two garage points. Five losses also open the next, so nobody is stuck behind one rider. In tests, a slow and clumsy rider beats the first two, and a rider without mistakes beats the last one by about five seconds.

### Stunt parks

Everywhere else flips are a bonus. Here they are the whole game: no clock, only points. Six parks open one after the other, the first after three levels.

| Park | Idea | Bronze | Silver | Gold |
|---|---|---|---|---|
| First Air | One trampoline row and one big ramp | 5,000 | 8,000 | 13,000 |
| Springs | Rows of three | 6,500 | 11,000 | 17,000 |
| Canyon | Trampolines on pillars above water | 5,500 | 9,000 | 17,000 |
| High Drop | Long falls | 4,000 | 8,000 | 16,000 |
| Moonlight | Rows of four, at night | 7,000 | 14,000 | 28,000 |
| The Summit | All of it | 9,000 | 18,000 | 36,000 |

The danger is greed. More turns are worth far more, points wait until the bike has landed, and a fall takes everything since the last gate. The third fall ends the run without a result. Without that limit, trying each jump until it works would be the best way to score, and without the rule that ground scores once, turning back to the best ramp would be.

The limits come from test riders. Holding the gas earns no medal in any park. One who tries up to two flips in each jump gets at least silver, and one who tries up to three gets gold, both letting go up to 0.14 s early or late. A clumsy rider who never flips still reaches every finish, so the next park always opens. Five failed runs open it too. Medals give one to three garage points, as in the levels. The style goal does not count parks, because they would give it away.

On high jumps the view opens until the ground shows. Judging when to stop turning is the skill, so the landing must be visible.

### Speed pieces

The first long roads could be ridden at any speed, so nothing was at stake. Now a piece that only speed can pass comes after every second gate, and from road 4 after every gate except beside a mega ramp. They get harder along the road and from road to road.

- **Wall:** loose stone, too steep for the tires, so the run-up has to carry the bike. Its foot and top are round: it asks for speed, not for a perfect angle.
- **Ravine:** a wide jump over water. Too slow falls in.
- **Falling bridge:** the planks drop behind the rider.

The ten levels have them too, one in First Light and up to three in Ridge Run. The last one stands just before the finish of each level.

A board shows the speed in km/h, so a failure is never a surprise. A gate stands right before each piece, so a failure costs seconds. Holding the gas alone does not finish a road: a test rider who did that got to 31 percent of road 1, and one who also balanced finished it.

### Volcano

The second quarter of every road and of Last Light crosses a volcano. A vent throws the bike up at a fixed speed whatever its own speed is, so the throw can be learned. The first one is harmless and leaves room for flips. The next one stands before a lake of lava, where the forward speed decides whether the bike reaches the far side. Smoke marks each vent from a distance.

### Goals

Twelve goals ask for things the medals do not: flips, chains, a long wheelie, distance in Last Light, a clean road. Each is worth one garage point.

### Tips

A tip shows once, just before the place it is about, and only until the level has been finished.

## 9. Camera

Side view that follows the bike, looks ahead in the direction of travel, and widens with speed. It never rotates. Shake is limited to hard landings and crashes. Time slows for about half a second after a crash. One setting turns both off.

## 10. Sound

- Engine: layered loops driven by rear wheel speed and throttle load.
- Surface: tire rolling, skid, suspension bottoming, landing weighted by impact speed.
- Track: planks that crack, and vents that erupt.
- Music: one quiet loop in the key of the event sounds. It has its own switch.
- The game must be fully playable muted.

## 11. Visual effects

Dust from a slipping rear wheel, landing dust scaled by impact, and speed-dependent background parallax. Effects report physics; none are decoration only. See [VISUAL_DIRECTION.md](VISUAL_DIRECTION.md).

## 12. Mobile UX

- Landscape only, with controls inside the safe area and at least 44 pt.
- App launch to riding in two taps or fewer.
- Interruptions pause the game.
- Settings: sound, music, haptics, camera effects, control size, left-handed layout, ghost.
- Vibration marks hard landings, crashes, and checkpoints only.
- Color is never the only signal.

## 13. Monetization (not in the MVP)

The game must be worth playing with none of this. Preferred model: the first ten levels free, one purchase for the rest. Cosmetic bikes are acceptable. Energy timers, pay-to-win upgrades, and interstitials between retries are ruled out, because they break pillar 2.

## 14. Success criteria for the MVP

- A new player finishes level 1 without instructions.
- Testers retry voluntarily after a crash.
- 60 fps on the oldest supported iPhone.
- Testers describe a crash as "I did X", not "the game did X".
