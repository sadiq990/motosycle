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
| Ground edge | `#2F4A50` |
| Bike | `#F2541B` |
| Rider and dark parts | `#1B2A30` |
| Interface text | `#14232A` |

Orange means "you". It is used for the bike and for the one primary action on a screen, and nowhere else.

## Shape

- Flat fills and confident silhouettes. No outlines, gradients on objects, or fake 3D.
- The rideable surface is always the highest-contrast edge on screen.
- Bike parts must read at 110 pixels long: two wheels, one body, one rider.

## Interface

- One typeface with two weights. The prototype uses Godot's built-in font; selecting a licensed typeface is Phase 3 work.
- Spacing in multiples of 8.
- During a ride, show only time, speed, and restart.

## Motion

- Interface transitions last 120 to 200 ms and ease out.
- Nothing may delay a retry.

## Avoid

Default Godot grey, neon on black, stock gradients, gritty textures, and any resemblance to Gravity Defied's line-art look.
