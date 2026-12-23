# Changelog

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
