# Testing

Run everything from Git Bash:

```bash
bash Tools/test.sh
```

It imports the project, checks that every script compiles, and runs each physics test in its own headless Godot process, six at a time. It takes about a minute here and exits with 1 on any failure. Logs go to `Tests-output/`. `JOBS=2` runs fewer at once; without enough free memory the engine itself crashes with exit codes such as 132 or 139. `TESTS="name name"` runs only those.

## What is covered

| Test | Proves |
|---|---|
| `settles_at_rest` | Suspension is stable and carries the bike |
| `accelerates_without_flipping` | Engine range is usable |
| `brakes_to_a_stop`, `brake_holds_on_slope` | Brakes stop and hold |
| `leans_in_air` | Lean works both ways |
| `conserves_angular_momentum` | Drive forces are honest pairs |
| `reports_landing` | Impact speed and air time match theory |
| `survives_hard_landing` | No tunneling and no joint failure |
| `crashes_on_head_contact`, `frame_contact_is_not_a_crash` | Crash rule |
| `restart_is_clean` | 20 restarts leave no trace |
| `keyboard_controls_the_bike` | Real key events reach the bike |
| `grip_differs_by_surface` | Rock, gravel, and ice behave differently |
| `checkpoint_retry`, `finish_completes_the_level` | Progress, clock, and panels |
| `rider_shapes_follow_lean` | Hits match the drawing |
| `loose_props_*`, `restart_resets_obstacles` | Props are fair, clear away, and come back |
| `panel_fits_screens`, `safe_area_margins` | Interface fits 16:9, 4:3, and 19.5:9 with a notch, and buttons are large enough |
| `touch_*`, `swapped_touch_sides` | Pads work together, slide, and never stick |
| `pause_*`, `app_switch_*` | Nothing moves while paused, and leaving the app pauses |
| `settings_*` | Settings are saved and take effect |
| `autopilot_rides_*` | Both tracks can be finished without a crash |
| `crash_throws_the_rider`, `retry_removes_the_thrown_rider` | The thrown rider holds together and leaves nothing behind |
| `dust_*`, `camera_shake_settles` | Effects match the surface and end |
| `sounds_loop_and_have_no_clipping` | Sound files are technically clean. It cannot judge how they sound. |
| `level_*` | Each level can be ridden for gold without a crash, and from every checkpoint to the next |
| `holding_gas_fails_*` | Level 2 and levels 4 to 10 stop a rider who only holds the gas |
| `levels_are_well_formed` | Names, medal order, run-out, and markers on level ground |
| `water_*`, `lying_*`, `hanging_*` | Water and a bike that cannot go on end the attempt |
| `medals_*`, `progress_*`, `levels_unlock_*` | Medals match the shown time, results survive a restart and bad data, and levels open in order |
| `app_*`, `skip_*`, `level_list_*` | List, ride, result, next level, and skip work, and fit every screen |
| `finishes_from_checkpoint_*`, `slow_rider_finishes` | No checkpoint or low speed leaves the rider stuck |

| `clock_ignores_time_away` | Time in another app is never counted |
| `credits_show_every_license` | The credits open, reach the last license, and close |
| `lean_stops_after_release`, `wheelie_does_not_loop_out` | The bike answers the player and does not run away |
| `gas_alone_gets_no_balance` | Holding only the gas gets no help, which the level design relies on |
| `backflip_scores_in_a_real_jump`, `tricks_need_a_survived_landing` | A flip is possible in Open Air, and only safe landings count |
| `ghost_*` | Rides are recorded, survive damaged files, and only a faster ride replaces them |
| `birds_fly_from_the_bike` | Every level has birds, and they flee and return |
| `daily_track_depends_on_the_day`, `daylight_limits_the_ride`, `last_light_is_recorded` | The daily track is stable, the light ends rides, and distances are saved |
| `sky_darkens_with_the_light` | The ground stands out at every time of day |
| `garage_*`, `hopper_*`, `hauler_*` | Medals open the garage, and every bike can finish every level |
| `slow_riders_fail_speed_pieces`, `signs_tell_the_truth` | Every speed piece stops a careful rider, and the speed on its board is enough |
| `early_levels_need_speed`, `late_levels_need_speed` | The same for the first ten levels |
| `fire_levels_need_speed`, `holding_gas_fails_fire_levels` | The same for the fire chapter |
| `clumsy_rider_finishes_*` | A late and rough rider finishes every level, so none needs the timing of a machine |
| `lava_chases_and_cools`, `hot_air_carries_the_bike`, `bombs_hit_who_does_not_dodge` | Each new hazard punishes what it should and nothing else |
| `rescue_brings_the_bike_level` | A lean against a steep tilt ends level |
| `rival_rides_fit_their_tracks` | Each recording stays on its track, ends at the finish, and is faster than the one before |
| `rivals_open_one_by_one`, `duel_is_won_and_lost` | What opens a rival, and what a win, a loss, and a tie do |
| `clumsy_rider_beats_the_first_rivals`, `fast_rider_beats_the_last_rivals` | The first rivals are for everyone, and the last are within reach |
| `duels_fit_screens` | The page, the bar, and the result fit every screen |
| `trampoline_throws_to_the_next`, `boost_pad_has_a_limit`, `rings_need_a_safe_landing` | Each stunt part does the same thing at every speed |
| `park_jump_counts_once`, `third_fall_ends_a_stunt_run` | Points cannot be collected by turning back or by endless tries |
| `stunt_medals_*` | Gas alone earns nothing, a clumsy rider arrives, and more flips earn better medals |
| `parks_open_one_by_one`, `stunts_fit_screens` | What opens a park, what a medal is worth, and the layout of the page and the result |
| `winter_levels_need_speed`, `holding_gas_fails_*_winter_levels` | The same for the winter chapter |
| `wind_moves_the_landing`, `avalanche_follows_the_slope`, `thin_ice_breaks_and_slides` | Each winter hazard does what its level teaches |
| `rocking_bike_can_go_back` | A bike that rolls back and forth at the foot of a climb is offered the way back |
| `game_opens_with_a_title`, `title_leads_everywhere`, `title_fits_screens` | Play goes on where the player stopped, every button leads to its page and back, and the title and its settings fit all screens |
| `playtests_open_everything` | Debug builds can open all levels without changing results |
| `lessons_wait_for_the_player`, `lesson_lights_its_pad` | The first minutes of a new player |
| `crashes_are_explained` | Each cause of a crash gets the right words, and an unclear one gets none |
| `help_comes_after_five_falls` | The help starts, makes the ride not clean, and ends at the next checkpoint |
| `new_chapter_has_an_opening`, `chapter_opening_fits_screens` | The scene comes once, leads on, and fits every screen |
| `winter_opens_after_eight_levels` | The third chapter opens and can be reached |
| `fire_opens_after_five_levels` | The second chapter opens and can be reached |
| `new_shape_keeps_the_medal` | A changed level never costs the player a finish or a medal |
| `stalled_bike_can_go_back` | A bike without speed is not trapped |
| `long_road_passes_through_the_night`, `long_road_opens_the_next` | The sky changes without a jump, the headlight comes on, and a finish leads to the next road |
| `holding_longer_turns_more_flips`, `flips_are_worth_more_each` | The catch lands every hold upright, and greed pays |
| `balancing_rider_survives_descents`, `corrections_never_flip` | A rider with human faults gets down a hill, and a correction stays one |
| `vent_throws_the_same_way`, `every_road_has_a_volcano` | A throw does not depend on speed, and no road lacks one |
| `outfits_change_only_the_looks` | The same controls give the same ride in every outfit |
| `every_outfit_draws`, `rivals_wear_their_own` | Outfits draw without faults, riding and thrown, and no two rivals share one |
| `goals_count_and_open_paints` | Every goal can be reached, is saved, and counts for the garage |
| `tips_stop_after_a_finish` | Tips show on the first ride only |
| `slow_motion_ends`, `music_loops_and_can_be_off` | Time returns to normal, and the music switch works |
| `release_settings_agree` | Version, icon, and font license are right in the export preset |

## Exported data

```bash
bash Tools/check_export.sh
```

It packs the game with the iOS preset, runs the pack, and compares every stored value of every level, resource, and scene with the project. It needs no export templates and takes about 15 seconds.

This check exists because the normal tests run from the project folder and cannot see export faults. On 2026-12-23 the first pack had no track in any level: Godot 4.7.2 emptied the packed arrays in `.tres` files while converting them to binary. `editor/export/convert_text_resources_to_binary` is therefore off in `project.godot`. Before turning it on again, for example after an engine update, run this check.

## Long rides, memory, and cost

```bash
godot=Tools/godot/Godot_v4.7.2-stable_win64_console.exe
$godot --headless --fixed-fps 60 --path GameProject --script res://tests/soak.gd -- wild the_gap 90
$godot --headless --fixed-fps 60 --path GameProject --script res://tests/soak.gd -- memory
$godot --path GameProject --script res://tests/performance.gd
```

Results on 2026-12-23:

- 90 simulated seconds of partly random riding on each of the ten levels: no axle below the ground, and at most 3.4 px between an axle and its suspension.
- Every level opened six times with five crashes each time: the number of objects, nodes, and resources returned to its starting value, and memory stayed at 34 MB.
- On a GeForce GT 730 without VSync, a frame took 5.1 to 5.8 ms at the median and at most 10.8 ms at the 99th percentile, so 60 fps has room to spare. The bike art is the largest part of the drawing cost. This says little about an iPhone.

## Frame rate independence

```bash
FPS=30 bash Tools/test.sh
FPS=144 bash Tools/test.sh
```

On 2026-12-23 the proving ground run of version 0.7.0 ended at the same position and time (8559.188 px, 14.725 s) at 30, 60, and 144 fps.

## Places to get stuck

```bash
Tools/godot/Godot_v4.7.2-stable_win64_console.exe --headless --fixed-fps 60 --path GameProject \
    --script res://tests/find_dead_ends.gd -- the_gap 400
```

It starts the bike at rest every 400 px and reports each place where neither riding on, leaning, nor crashing ends the situation. On 2026-12-23 it found none in the ten levels at a spacing of 400 to 700 px, so spots between those points are not covered.

## Looking at it

`tests/capture_levels.gd` takes the same options and saves the level list, the panels, and two views of every level.

`tests/capture.gd` rides the track in a real window and saves screenshots. Add `phone` after the folder for the shape, margins, and touch controls of an iPhone with a notch. The window ignores input, so typing elsewhere cannot disturb it. On a GeForce GT 730 the median and 95th percentile frame times were both 16.7 ms, limited by VSync.

## Not covered

- How the bike feels. Only a person can judge that.
- Any iPhone: performance, heat, real fingers, vibration, and the margins iOS reports. Touch and margins are tested with simulated values only.
- Exact repeatability across different processors.

## Playtest questions

1. After a crash, can you say what you did wrong?
2. Is lifting the front wheel too easy, too hard, or right?
3. Can you correct a bad takeoff in the air?
4. Does the bike feel heavy, light, or right?
5. Did you want another try?
6. Which level felt too hard for its place in the list, and where in it?
7. Did you notice what each level was teaching?
8. Is gold hard but possible?

## Daily tracks

```bash
$godot --headless --fixed-fps 60 --path GameProject --script res://tests/check_daily.gd -- 4 1
$godot --headless --fixed-fps 60 --path GameProject --script res://tests/check_daily.gd -- 1 1 road
$godot --headless --fixed-fps 60 --path GameProject --script res://tests/check_daily.gd -- duel 0
$godot --headless --fixed-fps 60 --path GameProject --script res://tests/daily_balance.gd -- 700
```

The first rides every stretch between gates on January 4, 2027, and fails if a simple rider cannot get through at any of six speeds. The next two do the same for a long road and for the track of a rival. The last rides four days without stopping at the given speed and prints the distance. Run them after changing a piece of track, the light, or the handling.
