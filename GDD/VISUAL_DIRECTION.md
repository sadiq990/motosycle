# Visual direction

## Idea

**Cold morning on high ground.** Pale sky, layered teal ridges fading into haze, and near-black ground in the foreground. The bike is the only warm object on screen, so the eye always finds it.

## Palette

| Role | Hex |
|---|---|
| Sky, top | `#C9D6D3` |
| Sky, horizon | `#F0E9DB` |
| Far ridge | `#A9BDBB` |
| Mid ridge | `#7A9897` |
| Near ridge | `#4C6D70` |
| Ground | `#14232A` |
| Soil, ramps, and ledges | `#1C313A` |
| Ground edge, grass, far limbs | `#2F4A50` |
| Sun | `#FBF6EA` |
| Bike and jersey | `#F2541B` |
| Orange in shade | `#C73F10` |
| Boots, plates, and panels | `#F0E9DB` |
| Rider and dark parts | `#1B2A30` |
| Interface text | `#14232A` |

Orange means "you". It is used for the bike and for the one primary action on a screen, and nowhere else.

## Shape

- Flat fills and confident silhouettes. No outlines, gradients on objects, or fake 3D.
- The rideable surface is always the highest-contrast edge on screen.
- Decoration on the ground stays under 20 pixels tall and matches the ground, so it never looks rideable.
- Bike parts must read at 110 pixels long: two wheels, one body, one rider.

## Interface

- One typeface with two weights: Barlow SemiBold for the clock, titles, and buttons, and Medium for the rest. Digits use fixed width.
- Spacing in multiples of 8.
- During a ride, show only time, speed, and restart.

## Motion

- Interface transitions last 120 to 200 ms and ease out.
- Nothing may delay a retry. Panel buttons work from the first frame.
- Dust marks contact, slip, and landings only. It fades within a second.
- Camera shake follows impact speed and never exceeds 20 pixels.

## Avoid

Default Godot grey, neon on black, stock gradients, gritty textures, and any resemblance to Gravity Defied's line-art look.
