# Gravity Rush (working title)

A 2D motorcycle physics game for iPhone, built with Godot 4 and GDScript.

**Status:** Phase 19. Twenty levels in three chapters, six stunt parks for flips, duels against six rivals, long roads through the night and past a volcano, a new Last Light track every day, and three bikes with paints and outfits to earn, with medals, saved progress, final art, sound, touch controls, tricks, a ghost of the best ride, goals, music, settings, and credits. Playable on Windows. The iOS export is prepared but has never been built or run on an iPhone.

## Run it

1. Put Godot 4.7.2 (standard Windows build) in `Tools/godot/`. See [Docs/TECH_STACK.md](Docs/TECH_STACK.md).
2. Run `Tools\play.cmd`, or `Tools\play.cmd edit` to open the editor.

| Key | Action |
|---|---|
| Up / W | Accelerate |
| Down / S | Brake |
| Left / A | Lean back |
| Right / D | Lean forward |
| Space / Enter | Back to the last checkpoint, or the next level after a finish |
| R | Restart the level |
| Esc / P | Pause and settings |

`Tools\play.cmd touch` shows the touch controls and lets the mouse press them, one at a time. Every level and the whole garage are open in these test builds, without changing your results. `Tools\play.cmd locked` shows the game as players will get it.

## Test it

In Git Bash: `bash Tools/test.sh`, and `bash Tools/check_export.sh` before a release. Details are in [Docs/TESTING.md](Docs/TESTING.md).

## Find your way around

| Path | Contents |
|---|---|
| [PROJECT.md](PROJECT.md) | Goals, rules, and decisions |
| [ROADMAP.md](ROADMAP.md) | Phases and what is left |
| `GDD/` | Game, physics, and visual design |
| `Docs/` | Architecture, tools, testing |
| `GameProject/` | The Godot project |
| `Skills/` | Record of installed Claude Code skills |
| `Tools/` | Launcher, test, and export check scripts |
| `.github/workflows/` | Unsigned iOS build check, started by hand |

No license has been chosen for this repository, so all rights are reserved by default. The skills in `.claude/skills/` keep their own licenses, stored in `Skills/licenses/`.
