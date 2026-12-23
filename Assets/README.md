# Assets

Source art and audio (layered files, stems, exports awaiting import). Godot only imports files inside `GameProject/`, so runtime copies go in `GameProject/assets/`.

Every asset needs a recorded origin before it ships:

| File | Origin | License | Used in |
|---|---|---|---|
| `GameProject/assets/audio/*.wav` | Synthesized by `Tools/make_sounds.py` | Original work | Bike, checkpoint, finish |
| `GameProject/assets/fonts/Barlow-*.ttf` | Barlow 1.408, Copyright 2017 The Barlow Project Authors, from [Google Fonts](https://github.com/google/fonts/tree/main/ofl/barlow) | SIL OFL 1.1 (`OFL.txt`) | All interface text |

| `GameProject/assets/ui/app_icon.png` | Rendered by `tests/render_icon.gd` from the game's art | Original work | App icon |

Everything else on screen is drawn in code. The OFL requires its license file to ship with the font, so keep `OFL.txt` in the export preset and Barlow in the credits.
