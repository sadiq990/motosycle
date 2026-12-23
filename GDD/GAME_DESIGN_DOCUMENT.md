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
- Session to session: unlock levels, improve medals, beat a personal best ghost.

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

One bike in the MVP. Behavior is specified in [GAMEPLAY_MECHANICS.md](GAMEPLAY_MECHANICS.md) and [PHYSICS_DESIGN.md](PHYSICS_DESIGN.md). Later bikes change handling, never raw superiority: a lighter bike rotates faster but forgives less.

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

## 6. Difficulty and progression

- Levels 1 to 3 should be finished by nearly every new player within five attempts.
- Difficulty rises in a sawtooth: each new idea starts easier than the previous level ended.
- Finishing a level unlocks the next. After ten failed attempts, the game offers to skip.
- Medals (bronze, silver, gold) come from time. Targets come from measured runs, not guesses.

## 7. Crash, checkpoint, restart

- A crash happens when the rider's head or torso touches solid ground, or the bike falls out of the level. Touching the frame is not a crash, and neither is being hit by a loose prop.
- On a crash the controls cut, the bike keeps its momentum, and a restart prompt appears.
- Checkpoints store position only. The bike returns upright and at rest.
- Restarting from a checkpoint keeps the clock running, including time spent crashed. A full restart resets it.

## 8. Completion and scoring

Both wheels past the finish while not crashed completes the level. The score is time. Flips are celebrated but give no time bonus, so there is only one leaderboard to understand. A "clean" mark is added for finishing without a checkpoint restart.

## 9. Camera

Side view that follows the bike, looks ahead in the direction of travel, and widens with speed. It never rotates. Shake is limited to hard landings and crashes and can be turned off.

## 10. Sound

- Engine: layered loops driven by rear wheel speed and throttle load.
- Surface: tire rolling, skid, suspension bottoming, landing weighted by impact speed.
- Music: sparse and low, thinning out on a crash.
- The game must be fully playable muted.

## 11. Visual effects

Dust from a slipping rear wheel, landing dust scaled by impact, and speed-dependent background parallax. Effects report physics; none are decoration only. See [VISUAL_DIRECTION.md](VISUAL_DIRECTION.md).

## 12. Mobile UX

- Landscape only, with controls inside the safe area and at least 44 pt.
- App launch to riding in two taps or fewer.
- Interruptions pause the game.
- Settings: sound, haptics, camera shake, control size, left-handed layout. Music gets its own control if music is added.
- Vibration marks hard landings, crashes, and checkpoints only.
- Color is never the only signal.

## 13. Monetization (not in the MVP)

The game must be worth playing with none of this. Preferred model: the first ten levels free, one purchase for the rest. Cosmetic bikes are acceptable. Energy timers, pay-to-win upgrades, and interstitials between retries are ruled out, because they break pillar 2.

## 14. Success criteria for the MVP

- A new player finishes level 1 without instructions.
- Testers retry voluntarily after a crash.
- 60 fps on the oldest supported iPhone.
- Testers describe a crash as "I did X", not "the game did X".
