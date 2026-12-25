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
| Water | `#3D6470` |
| Gold, silver, bronze | `#D3A02C`, `#93A5AA`, `#A8734A` |
| Bike and jersey | `#F2541B` |
| Orange in shade | `#C73F10` |
| Boots, plates, and panels | `#F0E9DB` |
| Rider and dark parts | `#1B2A30` |
| Interface text | `#14232A` |

Orange means "you". It is used for the bike and for the one primary action on a screen, and nowhere else.

## Skies

The colors above are the "day" sky. Dawn, overcast, and late sun shift the sky, ridges, and sun in `resources/skies/`, so neighbouring levels feel different. All four stay pale and cool to neutral, and the ground never changes, so the rideable edge reads the same everywhere.

Winter keeps the dark ground and lays a thick white edge on it, so the track is clearer than anywhere else. Ice is a thinner, blue edge with cracks. Snow falls behind the track and never in front of it. White Peak is ridden at night under northern lights, the only sky with color of its own; it stays above the ridges, far from the bike.

The fire levels use two warm, dark skies, ember and ash, with pale text and the headlight on. Lava is a darker red than the orange of the bike, and always has crust or a bright edge, so it is known by shape too.

Last Light blends day, late sun, dusk, and night. Long Road goes on to midnight and dawn. The moon rises on the left as the sun sets on the right, stars appear one after another, and the headlight is a soft warm beam. The nearest ridge stays lighter than the ground even at night, and ride text turns pale once the sky is dark.

## Chapter openings

When a chapter opens, the player's own bike rides into it while the volcano rises or the northern lights come up. The words are pale and few, and both buttons work from the first frame. It comes once, between two rides.

The pad that a lesson asks for has a pale frame that grows and fades. It is not orange, because every pad may be pressed at any time.

## Paint

The bike is the only strong color on screen, whatever its paint. Orange in the interface still means the main action.

## Outfits

Rider, Racer, Scout, Fox, Knight, Astronaut, and Viking. Each one is known by the outline of its helmet at riding size, and most have one loose or added part: a scarf, a tail, a plume, a pack, or fur. The jersey keeps the paint of the bike, and everything else is steel, pale, or a muted cloth color, so the bike stays the strongest color. Cloth streams back with speed and hangs down at rest. Outfits never change the hit shapes.

Every rival wears an outfit of their own, so they are known by shape as well as by color.

## Birds

Birds are flat silhouettes in the ridge or ground color, never orange. Sky flocks move slowly in a loose V, beat a few times, and glide. Birds on the ground are a small surprise, not a hazard, so they stay clear of checkpoints and obstacles.

A rival is a full bike and rider in their own colors, because in a duel both riders matter. No rival is orange, and a name stands over their head. On the bar at the top the player is a circle and the rival a diamond, so color is not the only sign.

The ghost is one pale shape with a ridge-colored outline, so it reads on sky and hills and is never mistaken for the player.

Trampolines and boost strips are ink with pale arrows that show what they do. Rings are the gold of the medals, with an ink edge for every sky.

## Shape

- Flat fills and confident silhouettes. No outlines, gradients on objects, or fake 3D.
- The rideable surface is always the highest-contrast edge on screen.
- Decoration on the ground stays under 20 pixels tall and matches the ground, so it never looks rideable.
- Bike parts must read at 110 pixels long: two wheels, one body, one rider.

## Interface

- One typeface with two weights: Barlow SemiBold for the clock, titles, and buttons, and Medium for the rest. Digits use fixed width.
- Spacing in multiples of 8.
- Medals show one, two, or three peaks, so rank never depends on color.
- A level card draws the real track. The card with orange ground is the one to ride next.
- During a ride, show only time, speed, style, and restart. Last Light shows light, distance, and speed.

## Motion

- Interface transitions last 120 to 200 ms and ease out.
- Nothing may delay a retry. Panel buttons work from the first frame.
- Dust marks contact, slip, and landings only. It fades within a second.
- Camera shake follows impact speed and never exceeds 20 pixels.

## Avoid

Default Godot grey, neon on black, stock gradients, gritty textures, and any resemblance to Gravity Defied's line-art look.
