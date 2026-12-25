# Architecture

## Flow

```
App -> TitleScreen (Play, and the way to every page)
App -> LevelSelect (level list)
 |  -> GameSession (one ride, signals: finished, crashed, next, levels, skip)
 +---- LevelCatalog, PlayerProgress

PlayerInput -> GameSession -> Motorcycle -> BikeWheel x2, BikeChassis
                   |              |
                   |              +-- signals: crashed, landed
                   +-- Terrain, Course, FollowCamera, Hud, Backdrop
```

Calls go down and signals go up. `Motorcycle` accepts three numbers through `set_controls()` and does not know where they come from, so the keyboard, touch controls, and the test autopilot all drive it the same way.

## Scripts

| Script | Responsibility |
|---|---|
| `app/app.gd` | Switches between the title, the level list, and a ride, and records results. `unlocks_all` opens everything in debug builds only |
| `progress/player_progress.gd` | Best times, crashes, and skips, and their file |
| `level/level_catalog.gd` | Playing order and which levels are open |
| `level/sky_palette.gd` | Colors of one sky |
| `ui/level_select.gd`, `level_card.gd` | Level list, and one level in it |
| `ui/medal_badge.gd` | Draws a medal |
| `ui/credits.gd` | Credits and license texts, laid out over several frames so the screen never freezes |
| `bike/bike_tuning.gd` | Handling numbers, as a resource |
| `bike/bike_wheel.gd` | Contact, suspension, drive, and brake for one wheel |
| `bike/bike_chassis.gd` | Mass setup and rider contact |
| `bike/motorcycle.gd` | Combines controls, wheels, lean, and air state |
| `bike/rider_figure.gd` | Draws the rider from joints, seated or thrown |
| `bike/rider_ragdoll.gd` | Jointed rider after a crash |
| `effects/ride_effects.gd` | Dust from a fixed pool |
| `audio/bike_audio.gd` | Engine, tire, and impact sounds |
| `bike/rider_pose.gd` | Rider joints for a given lean, shared by drawing and hit shapes |
| `bike/bike_visual.gd` | Draws the bike. Reads physics, never writes it. |
| `input/player_input.gd` | Reads the input map |
| `input/touch_controls.gd` | Thumb pads that press the same actions as the keyboard |
| `input/haptics.gd` | Vibration for events |
| `ride/trick_tracker.gd` | Recognizes tricks and keeps the style score |
| `ride/ghost_track.gd` | Records a ride and reads and writes its file |
| `ride/ghost_rider.gd` | Draws a recorded ride |
| `level/bird_figure.gd` | Draws one bird |
| `level/sky_birds.gd`, `ground_birds.gd` | Flocks in the sky, and birds that flee from the bike |
| `last_light/daily_course.gd` | Lays out the track of one day, a long road, or a duel, from ready-made pieces |
| `duel/rival.gd`, `rival_list.gd` | Who a rival is, their track, and what opens them (`resources/rivals.tres`) |
| `duel/rival_rider.gd` | Draws the rival from a recorded ride, with engine sound |
| `ui/duel_bar.gd`, `duel_card.gd` | Both riders on one line, and a rival in the list |
| `stunt/stunt_park.gd`, `stunt_list.gd` | One park with its medals, and what opens it (`resources/stunts.tres`) |
| `stunt/stunt_course.gd` | Lays out a park from the names of its pieces |
| `stunt/trampoline.gd`, `boost_pad.gd`, `air_ring.gd` | What throws the bike, speeds it up, and gives points in the air |
| `ui/stunt_card.gd` | A park in the list |
| `road/falling_bridge.gd` | A bridge whose planks drop behind the rider |
| `road/speed_sign.gd` | Board with the speed the next piece needs |
| `volcano/vent.gd` | A crack that erupts and throws the bike up |
| `volcano/lava_flow.gd` | Lava that chases the rider |
| `volcano/hot_air.gd` | Area that carries part of the bike's weight |
| `volcano/lava_bomb.gd` | A rock that falls on a marked place |
| `winter/ice_sheet.gd` | A bridge of ice that breaks and gives no grip |
| `winter/avalanche.gd` | Snow that chases the rider and follows the slope |
| `winter/wind.gd` | Area that pushes the bike along the track |
| `winter/snowfall.gd` | Snow and northern lights in the background |
| `ui/chapter_button.gd`, `chapter_picture.gd` | Turn to another page, and the first tile of the fire and winter chapters |
| `volcano/volcano_figure.gd` | Draws the volcano in the background |
| `goals/goal.gd`, `goal_list.gd` | One goal and how far the player is, and all of them |
| `ui/goals_page.gd`, `goal_card.gd` | The page of goals, and one goal on it |
| `road/journey_sky.gd` | Turns the distance on a long road into a sky |
| `last_light/daylight.gd` | Light left in a ride, and what brings it back |
| `last_light/falling_sky.gd` | Turns the light left into a sky |
| `garage/bike_model.gd`, `bike_paint.gd` | One bike, and one paint |
| `garage/rider_gear.gd`, `bike/helmet_figure.gd` | One outfit, and how each helmet is drawn |
| `garage/garage_catalog.gd` | All of them, and which is chosen |
| `ui/garage_screen.gd`, `garage_card.gd` | The garage, and one choice in it |
| `chapter/showcase.gd` | A screen behind which the player's bike rides by itself. The title and the chapter openings extend it |
| `title/title_screen.gd`, `title/play_button.gd` | First screen, and its large button |
| `ui/mode_card.gd` | Way into Last Light or a long road, on the level list |
| `effects/slow_motion.gd` | Slows time for a moment |
| `settings/game_settings.gd` | Player preferences and their file |
| `level/level_data.gd` | One level: shape, surfaces, obstacles, checkpoints, finish, sky, and medal times |
| `level/surface_type.gd`, `surface_zone.gd` | A kind of ground, and where it starts |
| `level/obstacle_placement.gd` | Which obstacle goes where |
| `level/course.gd` | Places markers and obstacles, tracks progress |
| `level/course_marker.gd` | Draws a checkpoint flag or the finish |
| `level/loose_prop.gd` | Movable obstacle that clears away after a hit |
| `level/shape_visual.gd` | Draws an obstacle from its collision shape |
| `level/terrain.gd` | Collision and ground drawing from the same points |
| `level/terrain_detail.gd` | Soil, grass, stones, and cracks |
| `level/backdrop.gd` | Sky, sun, mist, ridges, and trees |
| `camera/follow_camera.gd` | Follow, look-ahead, zoom, and shake |
| `ui/hud.gd` | Ride display, crash panel, and finish panel |
| `ui/pause_menu.gd` | Pause screen with settings |
| `ui/safe_area.gd` | Margins for the notch and home indicator |
| `game/riding_lesson.gd` | A tip that waits until the player has used a control |
| `game/crash_advice.gd` | Says why a ride ended |
| `chapter/chapter_opening.gd` | The scene that introduces a new chapter |
| `game/game_session.gd` | One ride: spawn, clock, crash, retry, finish, pause |

## Art, effects, and sound

`BikeVisual`, `RideEffects`, and `BikeAudio` read the bike and never write to it, so removing any of them leaves the ride identical. Each terrain body carries its `SurfaceType`, which wheels report through `surface()`.

Sounds come from `Tools/make_sounds.py` and play on the `Effects` bus. A limiter on the master bus prevents clipping.

## Interface

`resources/ui/theme.tres` holds every font, color, and button style. Scenes choose a variation (`Primary`, `Chip`, `Title`, `OnScene`) and avoid their own styles. Everything the player reads or presses goes under `SafeArea` in `scenes/ui/hud.tscn`. Buttons are at least 82 units, which is 44 pt on the shortest iPhone.

Pausing uses `SceneTree.paused`. The pads keep running while paused, because a finger may lift during the pause.

## Progress

`GameSession` does not know about progress or other levels. It reports with signals, and `App` writes to `PlayerProgress`. Results are stored under each level's `id`, so levels can be reordered but an `id` must never change after release. The file is written beside the old one and then swapped, so an interrupted save cannot damage earlier results.

Ghosts are kept in `user://ghosts`, one file per level, with 30 samples per second. A damaged file is ignored. `App` decides which ride to keep; `GameSession` only records and shows. Tests and capture scripts must set `App.ghost_folder`, or they would replace the player's ghosts.

## Changing a level

When a level changes so much that old times cannot be compared, raise its `revision` and copy its old medal times to `former_medal_times`. `PlayerProgress.follow_revision` then keeps the finish and the medal, and starts the best time over. The ghost gets a new file name.

## Last Light

A Last Light ride is a normal `GameSession` with a `Daylight` set. The session spends the light, and ends the ride when it is gone or the bike crashes. `App` supplies the track and saves the distance. A piece of track starts and ends on level ground, so pieces fit in any order. After changing one, run `tests/check_daily.gd`.

Ask for redraws in `_process`, never in a physics tick. The first version of the rival did the latter, was drawn four times per frame, and slowed a duel from 7 to 50 ms per frame.

The rides of the rivals are files in `assets/rivals`, made by `tests/record_rivals.gd`. They fit only the exact track and bike they were made with. After a change to `DailyCourse`, `rivals.tres`, or the handling of a bike, record them again. The test `rival_rides_fit_their_tracks` fails if one no longer fits. They are plain files, so the export preset lists them by name.

Changing `DailyCourse` changes the track of the current day, and every long road, for everyone who updates. Saved road times and ghosts then belong to the old shape. Do it only in a release.

## Long Road

A long road is a normal `GameSession` with checkpoints and `is_journey` set, which makes the sky follow the distance. `App` saves it like a level, under the ID `road_<number>`. The number seeds the layout.

`SkyPalette.darkness()` decides when text turns pale and how bright the headlight is, in both modes.

## Fixed timestep

Physics runs at 240 Hz regardless of display rate. Rendering reads the latest state. Because 240 is a whole multiple of 60 and 120, each frame on an iPhone covers the same number of ticks, so interpolation is off. If a display rate that does not divide 240 matters later, turn on `physics/common/physics_interpolation` and call `reset_physics_interpolation()` on spawn.

Up to 16 ticks can run per frame, so the game keeps real speed down to 15 fps.

## Collision layers

| Layer | Name | Collides with |
|---|---|---|
| 1 | terrain | nothing (static) |
| 2 | bike | terrain, loose |
| 3 | loose | terrain, bike, loose |
| 4 | rider | terrain (the thrown rider only) |

## Adding a level

1. Create a `LevelData` resource and list control points from left to right. Mark sharp ones in `corners`.
2. Add at least one surface zone. The first also covers everything before it.
3. Add obstacles from `scenes/obstacles/`.
4. Place checkpoints on level ground, clear of obstacles, and set `finish_x`. Leave about 2,000 px after the finish so the end wall stays off screen.
5. Fill in `id`, `title`, `idea` (short enough for a card), `sky`, and the medal times, and add the level to `levels/catalog.tres`.
6. Add it to `PLANS` in `tests/test_runner.gd` with a `_test_level_...` function, and look for places to get stuck: `tests/find_dead_ends.gd -- <id>`. The bike has no reverse.

Lessons from the levels so far:

- Give steps taller than about 20 px a 45 degree face. The rear wheel cannot climb a vertical one from a standstill.
- Keep water gaps wider than 200 px. The bike can wedge across a narrower one.
- Give steep walls a round foot and top. `DailyCourse._wall` has the shape.
- Ride a new level with `HumanRider`. What only the autopilot can pass is not fair.
- Two sharp crests need at least 60 px of level ground between them, or almost no speed works.
- Check slow riders as well as fast ones, and each checkpoint for enough run-up.
