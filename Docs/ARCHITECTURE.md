# Architecture

## Flow

```
PlayerInput -> GameSession -> Motorcycle -> BikeWheel x2, BikeChassis
                   |              |
                   |              +-- signals: crashed, landed
                   +-- FollowCamera, Hud, Terrain, Backdrop
```

Calls go down and signals go up. `Motorcycle` accepts three numbers through `set_controls()` and does not know where they come from, so the keyboard, touch controls, and the test autopilot all drive it the same way.

## Scripts

| Script | Responsibility |
|---|---|
| `bike/bike_tuning.gd` | Handling numbers, as a resource |
| `bike/bike_wheel.gd` | Contact, suspension, drive, and brake for one wheel |
| `bike/bike_chassis.gd` | Mass setup and rider contact |
| `bike/motorcycle.gd` | Combines controls, wheels, lean, and air state |
| `bike/bike_visual.gd` | Draws the bike. Reads physics, never writes it. |
| `input/player_input.gd` | Reads the input map |
| `level/level_data.gd` | Track control points and smoothing |
| `level/terrain.gd` | Collision and ground drawing from the same points |
| `level/backdrop.gd` | Sky and ridges |
| `camera/follow_camera.gd` | Follow, look-ahead, and zoom |
| `ui/hud.gd` | Ride display and crash prompt |
| `game/game_session.gd` | One attempt: spawn, clock, crash, restart |

## Fixed timestep

Physics runs at 240 Hz regardless of display rate. Rendering reads the latest state. Because 240 is a whole multiple of 60 and 120, each frame on an iPhone covers the same number of ticks, so interpolation is off. If a display rate that does not divide 240 matters later, turn on `physics/common/physics_interpolation` and call `reset_physics_interpolation()` on spawn.

Up to 16 ticks can run per frame, so the game keeps real speed down to 15 fps.

## Collision layers

| Layer | Name | Collides with |
|---|---|---|
| 1 | terrain | nothing (static) |
| 2 | bike | terrain |

## Adding a level

Create a `LevelData` resource, list control points from left to right, and mark sharp ones in `corners`. Assign it to `level` on the `Main` scene. The autopilot test shows whether the track can be ridden.
