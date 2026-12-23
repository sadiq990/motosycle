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

## Phase 3: Visual design
- [ ] Licensed typeface and final interface style
- [ ] Bike and rider art, animated crash
- [ ] Dust, landing, and skid effects
- [ ] Engine and surface audio

## Phase 4: Mobile
- [ ] Touch controls, safe areas, haptics
- [ ] Pause, settings, sound controls
- [ ] First run on a real iPhone. Do this early: it is the largest unknown.

## Phase 5: Content
- [ ] Keep `Restart` readable when tall ground is behind it
- [ ] Ten levels, each with one new idea (listed in the GDD)
- [ ] Level select, medals, saved progress

## Phase 6: Release
- [ ] Final name and store assets
- [ ] iOS export through a Mac or a cloud macOS build
- [ ] Performance, memory, and thermal tests on device
- [ ] TestFlight, then App Store review

## Maintenance
- [ ] Move to Godot 4.8 once 4.8.1 is out, and rerun every test
