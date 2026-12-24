# Project

**Goal:** a polished, original motorcycle trials game on the App Store.
**Platform:** iPhone, landscape. **Engine:** Godot 4, GDScript. **Development:** Windows.

## Rules

1. Physics comes first. No visual polish on top of handling that is not right.
2. Physics, input, camera, interface, and level code stay separate.
3. Every handling number lives in `BikeTuning`, not in code.
4. `Tools/test.sh` passes before every commit, and `Tools/check_export.sh` before every release.
5. Gravity Defied is inspiration only. Nothing is copied from it.
6. No monetization code before the core game is fun.

## Decisions

| Date | Decision | Why |
|---|---|---|
| 2026-12-23 | Godot 4.7.2, not 4.8 | It was already downloaded, and 4.8 was two weeks old. Upgrading is a deliberate step, listed in the roadmap. |
| 2026-12-23 | Rigid bodies with custom suspension forces | See [PHYSICS_DESIGN.md](GDD/PHYSICS_DESIGN.md) |
| 2026-12-23 | 240 Hz physics | Keeps suspension stable and is a whole multiple of 60 and 120 Hz displays |
| 2026-12-23 | Restart replaces the bike | No state can leak between attempts |
| 2026-12-23 | Text resources stay text in exports | Godot 4.7.2 loses packed arrays when it converts them. See [TESTING.md](Docs/TESTING.md). |
| 2026-12-24 | Daily tracks come from the date alone | Everyone gets the same track with no server, account, or network access |
| 2026-12-24 | Medals open bikes, not money | Rule 6, and pillar 2 of the design document |
| 2026-12-23 | Tests live in `GameProject/tests/` | Godot can only load scripts inside the project |

## Open questions

- **Name.** "Gravity Rush" is the title of a Sony game series. A new name is needed before any store page, and the repository is public. The name is set once, in `project.godot`. Changing it also moves the save folder on desktop, so old results there stay behind.
- **Bundle identifier and Apple Developer account.** Needed for a signed build. `export_presets.cfg` holds the placeholder `com.example.trialsgame`.
- **Oldest supported iPhone.** Sets the performance target.
