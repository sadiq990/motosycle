# Architecture

## Flow

```
PlayerInput -> GameSession -> Motorcycle -> BikeWheel x2, BikeChassis
                   |              |
                   |              +-- signals: crashed, landed
                   +-- Terrain, Course, FollowCamera, Hud, Backdrop
```

Calls go down and signals go up. `Motorcycle` accepts three numbers through `set_controls()` and does not know where they come from, so the keyboard, touch controls, and the test autopilot all drive it the same way.

## Scripts

| Script | Responsibility |
|---|---|
| `bike/bike_tuning.gd` | Handling numbers, as a resource |
| `bike/bike_wheel.gd` | Contact, suspension, drive, and brake for one wheel |
| `bike/bike_chassis.gd` | Mass setup and rider contact |
| `bike/motorcycle.gd` | Combines controls, wheels, lean, and air state |
| `bike/rider_pose.gd` | Rider joints for a given lean, shared by drawing and hit shapes |
| `bike/bike_visual.gd` | Draws the bike. Reads physics, never writes it. |
| `input/player_input.gd` | Reads the input map |
| `level/level_data.gd` | One level: shape, surfaces, obstacles, checkpoints, finish |
| `level/surface_type.gd`, `surface_zone.gd` | A kind of ground, and where it starts |
| `level/obstacle_placement.gd` | Which obstacle goes where |
| `level/course.gd` | Places markers and obstacles, tracks progress |
| `level/course_marker.gd` | Draws a checkpoint flag or the finish |
| `level/loose_prop.gd` | Movable obstacle that clears away after a hit |
| `level/shape_visual.gd` | Draws an obstacle from its collision shape |
| `level/terrain.gd` | Collision and ground drawing from the same points |
| `level/backdrop.gd` | Sky and ridges |
| `camera/follow_camera.gd` | Follow, look-ahead, and zoom |
| `ui/hud.gd` | Ride display, crash panel, and finish panel |
| `game/game_session.gd` | One ride: spawn, clock, crash, retry, finish |

## Fixed timestep

Physics runs at 240 Hz regardless of display rate. Rendering reads the latest state. Because 240 is a whole multiple of 60 and 120, each frame on an iPhone covers the same number of ticks, so interpolation is off. If a display rate that does not divide 240 matters later, turn on `physics/common/physics_interpolation` and call `reset_physics_interpolation()` on spawn.

Up to 16 ticks can run per frame, so the game keeps real speed down to 15 fps.

## Collision layers

| Layer | Name | Collides with |
|---|---|---|
| 1 | terrain | nothing (static) |
| 2 | bike | terrain, loose |
| 3 | loose | terrain, bike, loose |

## Adding a level

1. Create a `LevelData` resource and list control points from left to right. Mark sharp ones in `corners`.
2. Add at least one surface zone. The first also covers everything before it.
3. Add obstacles from `scenes/obstacles/`.
4. Place checkpoints on level ground, clear of obstacles, and set `finish_x`. Leave about 2,000 px after the finish so the end wall stays off screen.
5. Assign the level to `level` on the `Main` scene, and give it autopilot tests like those for the proving ground.
