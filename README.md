# Gravity Rush (working title)

A 2D motorcycle physics game for iPhone, built with Godot 4 and GDScript.

**Status:** Phase 2. One bike and a proving track with checkpoints, a finish, three surfaces, and obstacles. Playable on Windows with a keyboard.

## Run it

1. Put Godot 4.7.2 (standard Windows build) in `Tools/godot/`. See [Docs/TECH_STACK.md](Docs/TECH_STACK.md).
2. Run `Tools\play.cmd`, or `Tools\play.cmd edit` to open the editor.

| Key | Action |
|---|---|
| Up / W | Accelerate |
| Down / S | Brake |
| Left / A | Lean back |
| Right / D | Lean forward |
| Space / Enter | Back to the last checkpoint |
| R | Restart the level |

## Test it

In Git Bash: `bash Tools/test.sh`. Details are in [Docs/TESTING.md](Docs/TESTING.md).

## Find your way around

| Path | Contents |
|---|---|
| [PROJECT.md](PROJECT.md) | Goals, rules, and decisions |
| [ROADMAP.md](ROADMAP.md) | Phases and what is left |
| `GDD/` | Game, physics, and visual design |
| `Docs/` | Architecture, tools, testing |
| `GameProject/` | The Godot project |
| `Skills/` | Record of installed Claude Code skills |
| `Tools/` | Launcher and test script |

No license has been chosen for this repository, so all rights are reserved by default. The skills in `.claude/skills/` keep their own licenses, stored in `Skills/licenses/`.
