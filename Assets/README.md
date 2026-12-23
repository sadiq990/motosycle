# Assets

Source art and audio (layered files, stems, exports awaiting import). Godot only imports files inside `GameProject/`, so runtime copies go in `GameProject/assets/`.

Every asset needs a recorded origin before it ships:

| File | Origin | License | Used in |
|---|---|---|---|
| `GameProject/assets/audio/*.wav` | Synthesized by `Tools/make_sounds.py` | Original work | Bike, checkpoint, finish |

The game uses no external assets. Everything on screen is drawn in code.
