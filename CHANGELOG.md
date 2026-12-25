# Changelog

## 0.19.0 (2026-12-25)

### Added
- A title screen. Play goes on where the player stopped, and the player's own bike rides behind it from day into night.
- A main menu button in the pause menu.
- Settings can be opened from the title, and not only during a ride.
- 3 more tests.

### Fixed
- Settings changed in the pause menu were lost when the player left the ride from there.

### Changed
- The game opens with the title instead of the level list or the first ride.
- Debug builds open every level and the whole garage, for playtests. `play.cmd locked` replaces `play.cmd unlock`. Release builds are always locked.

## 0.18.0 (2026-12-25)

### Added
- Seven outfits for the rider: Rider, Racer, Scout, Fox, Knight, Astronaut, and Viking. Scarves, tails, and plumes move with the wind.
- Four paints: Frost, Copper, Aurora, and Champion.
- An outfit of their own for each of the six rivals.
- 3 more tests.

### Changed
- The garage has a tab each for bikes, paints, and riders. Paints with two colors show both.

## 0.17.0 (2026-12-25)

### Added
- A new player starts in First Light and not in a list of closed levels.
- Lessons for gas, brake, and leaning that stay until the player has tried them. The right touch pad pulses.
- One line after a crash that says why it happened, such as too little speed at a board.
- Help after five falls in one place: the rider steadies the bike until the next checkpoint.
- A scene when the fire or winter chapter opens.
- 7 more tests.

## 0.16.0 (2026-12-24)

### Added
- Winter, a third chapter of five levels: First Snow, Thin Ice, Headwind, Avalanche, and White Peak. It opens after eight levels.
- Ice on lakes that breaks behind the rider, avalanches that are fast downhill and slow uphill, and wind that changes every jump.
- Falling snow, and northern lights over the last level.
- 17 more tests.

### Changed
- The goal "All ten" is now called "Ten down", because there are twenty levels.

### Fixed
- A bike that rolled back and forth at the foot of a wall was never offered the way back to the checkpoint. Now it is, after 6 seconds without progress.

## 0.15.0 (2026-12-24)

### Added
- Stunt parks: six tracks that are ridden for points instead of time, with medals of their own. The first opens after three levels.
- Trampolines that throw the bike from one to the next, strips that speed it up, and rings in the air worth 200 points.
- Three falls for each run. A fall takes the points since the last gate, and only a run that reaches the finish counts.
- Points that are landed but not safe yet stand behind the score.
- On the high jumps of a park the view opens until the ground shows.
- A sound for trampolines, and 11 more tests.

## 0.14.0 (2026-12-24)

### Added
- Duels: six rivals, each with a name, a bike, colors, and a track of their own. They ride beside the player, and the first one across the finish wins.
- A bar that shows both riders on the track and the distance between them, and short messages when one passes the other.
- A page for the rivals in the level list. The first rival opens after three levels, and each one beaten opens the next and gives two points for the garage. After five lost duels the next one opens too.
- The engine of the rival, heard from where they are.
- 6 more tests, and a tool that records the rides of the rivals.

## 0.13.0 (2026-12-24)

### Added
- Fire, a second chapter of five levels: Ember Field, Outrun, Hot Air, Fire Rain, and The Crater. It opens after five levels.
- Lava that chases the rider, hot air that carries the bike over wide lakes, and rocks that fall on marked places.
- A tenth paint, Magma.
- 17 more tests. Three of them ride every level with a slow and clumsy rider.

### Changed
- Leaning against a bike that points far up or down in the air brings it back to level and holds it there.
- The tracks of Last Light and the long roads changed.

### Fixed
- Walls could hardly be passed by a person. Their sharp foot took most of the speed and threw the bike on its back, and only the exact timing of the test rider got over. They now have a round foot and top and a face of loose stone, so speed decides. This changes Long Shadow, Steps, Backbone, Ridge Run, and the long roads. Best times and medals stay.

## 0.12.0 (2026-12-24)

### Added
- A volcano on every long road and in Last Light: dark rock with glowing cracks, lava at the bottom of the gaps, and an erupting mountain in the background.
- Vents that throw the bike up, one kind beside safe ground for flips and one before a lake of lava.
- Twelve goals. Each one is worth a point for the garage, and three new paints wait at the end.
- Short tips on the first ride of four levels and on road 1.
- Sounds for falling planks and for eruptions.
- 6 more tests.

### Changed
- Leaning is much safer on the way down a hill. In a short hop the lean sets the angle of the bike instead of spinning it, a lean back to level never grows into a flip, and the brake cannot throw the rider over the bars. In a test with slow and clumsy riders on four steep hills, crashes fell from 86 to 4 in 96 rides. Holding only the gas gets no more help than before.
- The tracks of Last Light and the long roads changed.

## 0.11.0 (2026-12-24)

### Added
- Every one of the ten levels now has one to three walls, ravines, or falling bridges that need speed, with a checkpoint before each.
- A bike that has run out of speed is offered the way back to the checkpoint with one tap.
- 4 more tests.

### Changed
- The levels are longer, so their medal times are new. Finished levels stay finished and medals already earned stay, but best times and ghosts start over.

## 0.10.0 (2026-12-24)

### Added
- Long Road: roads of 800 m and more, numbered without end, with checkpoints and medals. The ride starts by day, goes through sunset and a night with a moon and stars, and ends at dawn.
- A headlight that comes on in the dark, in Last Light too.
- Three obstacles that only speed can pass, on long roads and in Last Light: walls too steep for the tires, ravines, and plank bridges that fall behind the rider. A board before each shows the speed it needs.
- On long roads the button at the top goes back to the last gate instead of the start.
- The moon rises in the last light of a Last Light ride.
- 4 more tests.

### Changed
- The tracks of Last Light changed.

## 0.9.0 (2026-12-24)

### Added
- Mega ramps in Last Light, about every third gate, with 1.4 seconds or more in the air: room for one to three flips.
- A live count of the flips in the air, with a tone that rises on each turn and the points they are worth.
- Style points in Last Light, with their own best score.
- 2 more tests.

### Changed
- A held lean spins about twice as fast. The first flip takes about 0.8 seconds, and each one after it about 0.3.
- Letting go after a flip catches the bike and turns its wheels to the ground, which takes about 0.3 seconds. Holding on for too long is still a crash.
- Every further flip in a jump is worth more: 500, 2000, 4500, 8000 points, and so on.
- The tracks of Last Light changed.

### Fixed
- Grass far from the start of a long track could fail to draw.

## 0.8.0 (2026-12-24)

### Added
- Last Light: a long track that changes every day, ridden against fading light. Gates and tricks bring light back.
- Garage: the bikes Trail, Hopper, and Hauler, and six paints, opened with medal points.
- Slow motion after a crash, a burst of paint color and a rising tone for tricks, and a quiet music loop with its own switch.
- `tests/check_daily.gd` proves that daily tracks can be ridden, and `tests/daily_balance.gd` measures how far riders get.
- 12 more tests.

### Changed
- "Camera shake" in the settings is now "Camera effects" and also controls slow motion.
- The ground is drawn in columns, so long tracks open quickly.

## 0.7.0 (2026-12-23)

### Added
- Flocks of birds in the sky, and birds beside the track that fly off when the bike comes near.
- Style points for backflips, front flips, big air, and wheelies, with a multiplier for chains. The best score of each level is saved.
- A ghost of the fastest recorded ride, with the time ahead or behind at each checkpoint. The pause menu can turn it off.
- 8 more tests.

### Changed
- Rotation in the air stops soon after the player lets go. Before, a quarter-second lean kept turning the bike 108 degrees in the next 1.5 seconds; now it turns about 30.
- Holding a lean spins the bike faster, so a flip takes about one second instead of 1.9.
- Leaning back under gas now lifts the front wheel to about 35 degrees instead of 7, and holds it there.
- The third checkpoint of The Gap is earlier, for a longer run-up to the widest gap.
- `Tools/test.sh` accepts `JOBS` and `TESTS`.

### Fixed
- The clock could stay at zero if the window never reported that it had the focus.

## 0.6.0 (2026-12-23)

### Added
- Credits, opened from the level list, with the license of the typeface, the engine, and everything inside the engine.
- App icon, drawn from the game's own art by `tests/render_icon.gd`.
- iOS export preset, and a workflow that builds the app for iPhone without signing it. The workflow has not been run yet.
- `Tools/check_export.sh` packs the game, runs the pack, and compares every stored value with the project.
- `tests/soak.gd` rides every level with random input and watches memory. `tests/performance.gd` measures the cost of each level.
- 3 more tests.

### Fixed
- Exported builds lost the track shape, sharp corners, and checkpoints of every level, and the ridge colors of every sky. Godot 4.7.2 emptied packed arrays while converting text resources to binary, so that conversion is now off.
- The clock kept running on the crash panel while the player was in another app.

Handling is unchanged: the autopilot still finishes the proving ground at the same position and time.

## 0.5.0 (2026-12-23)

### Added
- Ten levels, each built around one skill: First Light, Long Shadow, Open Air, Loose Stone, Washboard, Steps, The Gap, Backbone, Drop Line, and Ridge Run.
- A level list as the first screen. Each card shows the real shape of its track.
- Gold, silver, and bronze medals for time, marked with three, two, or one peak.
- Best times, unlocked levels, and clean rides are saved on the device.
- After ten crashes on a level, the crash panel offers to skip it.
- Water, which ends the ride, and four skies: dawn, day, overcast, and late sun.
- `Tools\play.cmd unlock` opens every level for a playtest.
- `tests/find_dead_ends.gd` finds places where the bike can get stuck, and `tests/capture_levels.gd` saves screenshots of every level and menu.
- 22 more tests.

### Changed
- A bike that lies still on its back, or hangs on its frame while the engine moves nothing, now counts as a crash. Before, the player could be stuck.
- The crash and finish panels place their buttons side by side.
- Space and Enter go to the next level after a finish.

Handling is unchanged: the autopilot still finishes the proving ground at the same position and time.

## 0.4.0 (2026-12-23)

### Added
- Touch controls: four thumb pads that react to a large area and allow sliding between neighbours.
- Pause menu with resume, back to checkpoint, and restart. It opens by itself when the player leaves the app.
- Settings for sound, vibration, camera shake, large controls, and swapped sides, saved on the device.
- Vibration on hard landings, crashes, and checkpoints.
- Margins for the notch, rounded corners, and home indicator.
- `Tools\play.cmd touch` tries the touch controls with a mouse.
- 8 more tests.

### Changed
- Every button is at least 44 pt on the smallest iPhone screen.
- Clock and corner buttons stay readable over any background.

## 0.3.0 (2026-12-23)

### Added
- New bike and rider art, drawn in code.
- The rider is thrown from the bike in a crash.
- Dust that matches the surface, landing bursts, and camera shake.
- A low sun, mist, conifers, soil, grass, and cracks in ice.
- Engine, tire, landing, crash, checkpoint, and finish sounds, all synthesized by `Tools/make_sounds.py`.
- Barlow typeface for all interface text, with fixed-width digits so the clock holds still.
- 7 more tests.

### Changed
- Bolder time and titles, pressed states on buttons, and a short panel animation.
- The test script stops if the asset import does not finish.

Handling is unchanged: the autopilot still finishes at the same position and time.

## 0.2.0 (2026-12-23)

### Added
- Checkpoints, a finish line, and a completion screen that notes a ride without a retry.
- Rock, gravel, and ice, each with its own grip and look.
- Reusable obstacles: kicker ramp, two ledges, log, and crate.
- Proving Ground, a track that uses all of them. It is now the level that opens.
- Space or Enter returns to the last checkpoint.
- 13 more tests, including a finish from every checkpoint and at low speed.

### Changed
- The rider's hit shapes follow the lean, so they match the drawing.
- Only solid ground crashes the rider. Loose props do not.

### Fixed during development
- Pushed props could pile up against a ramp and trap the bike. A prop now clears away one second after the bike hits it.

## 0.1.0 (2026-12-23)

### Added
- Motorcycle with two simulated wheels, suspension, engine, brakes, and lean.
- Landing and crash detection, and instant restart.
- Test track, follow camera, layered backdrop, and ride display.
- 13 headless physics tests and a test script.
- Design and technical documents, and 15 audited Claude Code skills.

### Fixed during development
- Bike crept down slopes with the brake held.
- Bike rocked for over a second after stopping.
