# Installed skills

15 project-level skills in `.claude/skills/`, installed 2026-12-23. Nothing was installed at user level.

## Sources

| ID | Repository | Commit | License |
|---|---|---|---|
| A | [gamedev-skills/awesome-gamedev-agent-skills](https://github.com/gamedev-skills/awesome-gamedev-agent-skills) | `2edd54a2af7234030770e862b155057df79988be` | Apache-2.0 |
| B | [jame581/GodotPrompter](https://github.com/jame581/GodotPrompter) | `d791c0eb50ef973d4d5645ac42dbe08b2a663694` | MIT |

License texts are in `Skills/licenses/`. The skills are unmodified apart from line endings.

## Skills

Each is at `.claude/skills/<name>/`. Claude loads one when a task matches its description, or when you type `/<name>`.

| Skill | Source | Purpose | When to use it |
|---|---|---|---|
| `godot-gdscript` | A | Typed GDScript and a compile check | Writing or fixing any `.gd` file |
| `godot-physics` | A | Bodies, layers, contacts | Changing bike or terrain collision |
| `physics-tuning` | A | Timestep, damping, tunneling | Jitter, instability, handling changes |
| `godot-gdscript-headless-testing` | A | Tests with real exit codes | Adding tests or CI |
| `godot-debugging` | B | Finding faults | An error or behavior with no clear cause |
| `godot-code-review` | B | Review checklist | Before merging a feature |
| `level-design` | A | Pacing and measured jumps | Building the ten levels |
| `game-feel` | A | Shake, hit-stop, easing | Phase 3 feedback |
| `camera-systems` | A | Follow, look-ahead, bounds | Camera changes |
| `particles-vfx` | B | Particle effects | Dust and landing effects |
| `audio-design` | A | Mix, buses, variation | Phase 3 audio |
| `godot-ui-control` | A | Layout, themes, containers | Menus and ride display |
| `mobile-development` | B | iOS specifics, lifecycle, safe area | Phase 4 |
| `performance-optimization` | A | Profiling and budgets | Phase 6, or a frame rate problem |
| `godot-export` | A | Export presets and command line | Phase 6 |

## Verification

- `claude plugin validate .claude/skills` passed on Claude Code 2.1.341.
- Every main skill file was read. Reference files were scanned for commands, links, credentials, and hidden characters, and read in part.
- Two skills include a script, both short GDScript files. Both were read: neither writes files nor uses the network. The compile check is used by `Tools/test.sh`; the frame timer has not been run.
- No install scripts were run. There are no external dependencies beyond Godot.
- The skills target Godot 4.7 and 4.8. Some examples cover Unity or C# and do not apply here.

## Needs already covered

| Need | Covered by |
|---|---|
| Art direction | `frontend-design`, already enabled for this user, and `GDD/VISUAL_DIRECTION.md` |
| Code review and Git | Built into Claude Code |
| Game design and documentation | No skill added. The documents in `GDD/` and `Docs/` are the reference. |

## Updating

Clone the source, compare the skill folder with ours, read the changes, copy the folder, and update the commit above.
