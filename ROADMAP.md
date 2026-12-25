# Roadmap

## Phase 0: Environment (done)
- [x] Project structure, Git, design documents
- [x] Skills audited and installed

## Phase 1: Playable prototype (done, awaiting playtest)
- [x] Two-wheel physics, suspension, engine, brakes, lean
- [x] Air rotation, landing detection, crash detection
- [x] Test track, camera, time and speed display, restart
- [x] Automated physics tests
- [ ] A person plays it and signs off on the feel

## Phase 2: Gameplay foundation (built, awaiting playtest)
- [x] Checkpoints, finish line, completion screen
- [x] Surface types with different grip
- [x] Ramps, ledges, and loose obstacles as reusable level pieces
- [x] Rider hit shapes that follow the lean animation
- [ ] Tune handling from playtest notes

## Phase 3: Visual design (built, awaiting review)
- [x] Bike and rider art, animated crash
- [x] Dust, landing, and skid effects, camera shake
- [x] Sun, mist, trees, and ground detail
- [x] Engine, surface, and event sounds
- [x] Interface weight, pressed states, and panel motion
- [x] Licensed typeface
- [ ] A person listens to the sounds and signs off on them

## Phase 4: Mobile (built on Windows, not yet run on an iPhone)
- [x] Touch controls, safe areas, haptics
- [x] Pause, settings, sound control, and an option to turn off camera shake
- [x] `Restart` stays readable when tall ground is behind it
- [ ] A person tries the touch controls with two thumbs
- [ ] First run on a real iPhone. Do this early: it is the largest unknown.

## Phase 5: Content (built, awaiting playtest)
- [x] Ten levels, each with one new idea (listed in the GDD)
- [x] Level select, medals, saved progress
- [x] Skip offered after ten crashes on a level
- [ ] Adjust difficulty and medal times after people have ridden the levels

## Phase 6: Release (prepared on Windows, blocked on a Mac build and an iPhone)
- [x] Credits screen with every license text
- [x] Long random rides and memory checks on every level
- [x] App icon
- [x] iOS export preset, checked by packing and running the game data
- [x] Workflow for an unsigned iOS build on a macOS runner (written, never run)
- [ ] First run of that workflow
- [ ] Final name, bundle identifier, and store assets
- [ ] Signed build, which needs an Apple Developer account
- [ ] Performance, memory, and thermal tests on device
- [ ] TestFlight, then App Store review

## Phase 7: Feel and life (built, awaiting playtest)
- [x] Precise air control, held flips, and stable wheelies
- [x] Birds in the sky and beside the track
- [x] Style points and a ghost of the best ride
- [ ] A person plays it and signs off on the new handling
- [x] More jumps long enough for a flip

## Phase 8: Reasons to return (built, awaiting playtest)
- [x] Last Light, a new track every day
- [x] Garage with three bikes and six paints
- [x] Slow motion, trick bursts, and music
- [x] Draft of the App Store text
- [x] Mega ramps, several flips in one jump, and a live count
- [ ] A person listens to the music and signs off on it
- [ ] Adjust the light and the medal points after people have played

## Phase 10: Night (built, awaiting playtest)
- [x] Long Road, from day through a moonlit night to dawn
- [x] Moon, stars, and a headlight
- [x] Walls, ravines, and falling bridges that need speed
- [x] Speed pieces in the ten levels
- [ ] Adjust the medal times of the roads after people have played

## Phase 12: Volcano, balance, and goals (built, awaiting playtest)
- [x] Manual balance on descents, measured with human-like riders
- [x] Volcano with lava and vents on every road
- [x] Twelve goals and three paints
- [x] Tips on the first ride
- [ ] A person rides down the hills and signs off on the balance

## Phase 13: Fire (built, awaiting playtest)
- [x] Second chapter with five levels
- [x] Chasing lava, hot air, and falling rocks
- [x] Walls that a person can ride
- [ ] Adjust the medal times of the chapter after people have played

## Phase 14: Rivals (built, awaiting playtest)
- [x] Six rivals with their own tracks, bikes, colors, and words
- [x] Live distance, overtaking, and a result against the rival
- [x] A page for duels in the level list
- [ ] Adjust the pace of the rivals after people have played

## Phase 15: Stunts (built, awaiting playtest)
- [x] Trampolines, boost strips, and rings
- [x] Six parks with medals for points
- [x] Three falls for each run, and ground that scores once
- [x] A view that opens on high jumps
- [ ] Adjust the medal limits after people have played

## Phase 16: Winter (built, awaiting playtest)
- [x] Thin ice, avalanches, wind, snow, and northern lights
- [x] Five levels that open after eight others
- [x] A way back for bikes that rock at the foot of a climb
- [ ] Adjust speeds and medal times after people have played

## Phase 17: First five minutes (built, awaiting playtest)
- [x] The first start opens the first level
- [x] Lessons that wait for the player, with a pulsing pad
- [x] A line that explains each crash
- [x] Help after five falls in one place
- [x] A scene when a chapter opens
- [ ] Watch a person who has never seen the game play it, without helping

## Phase 18: Outfits (built, awaiting playtest)
- [x] Seven outfits, and four more paints
- [x] A garage with a tab for bikes, paints, and riders
- [x] An outfit for every rival
- [ ] Ask people which outfits they want first, and adjust the points

## Phase 19: Title screen (built, awaiting playtest)
- [x] A title with a large Play button, the player's own bike, and settings
- [x] One tap to every page, and a way back to the title
- [x] Everything open in debug builds, for playtests. Release builds stay locked

## Maintenance
- [ ] Move to Godot 4.8 once 4.8.1 is out, and rerun every test
