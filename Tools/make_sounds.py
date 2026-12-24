"""Synthesizes every game sound. Needs Python 3 and numpy.

    python Tools/make_sounds.py

Output goes to GameProject/assets/audio. The random seed is fixed, so running it
again gives identical files. Loops carry a WAV loop marker, which Godot reads.
"""
import struct
from pathlib import Path

import numpy as np

RATE = 44100
OUT = Path(__file__).resolve().parent.parent / "GameProject" / "assets" / "audio"
rng = np.random.default_rng(7)


def save(name, sound, peak, loop=False, rate=RATE):
    sound = sound - sound.mean() if loop else sound
    data = (sound / np.abs(sound).max() * peak * 32767).astype("<i2").tobytes()
    chunks = b"fmt " + struct.pack("<IHHIIHH", 16, 1, 1, rate, rate * 2, 2, 16)
    chunks += b"data" + struct.pack("<I", len(data)) + data
    if loop:
        body = struct.pack("<9I", 0, 0, 1000000000 // rate, 60, 0, 0, 0, 1, 0)
        body += struct.pack("<6I", 0, 0, 0, len(data) // 2 - 1, 0, 0)
        chunks += b"smpl" + struct.pack("<I", len(body)) + body
    (OUT / f"{name}.wav").write_bytes(b"RIFF" + struct.pack("<I", 4 + len(chunks)) + b"WAVE" + chunks)


def band_noise(count, low, high):
    """Noise limited to a band. Built from a spectrum, so it loops without a seam."""
    freq = np.fft.rfftfreq(count, 1 / RATE)
    shape = 1 / (1 + (low / np.maximum(freq, 1)) ** 4) / (1 + (freq / high) ** 4)
    phase = np.exp(2j * np.pi * rng.random(freq.size))
    sound = np.fft.irfft(np.sqrt(shape) * phase, count)
    return sound / np.abs(sound).max()


def times(seconds):
    return np.arange(int(RATE * seconds)) / RATE


def engine():
    """A single-cylinder bark: one decaying burst per firing, wrapped to loop."""
    count, firings = RATE, 44
    out = np.zeros(count)
    t = times(0.12)
    for i in range(firings):
        strength = 1 + rng.uniform(-0.12, 0.12)
        burst = (1.0 * np.sin(2 * np.pi * 92 * t) * np.exp(-t * 34)
                 + 0.7 * np.sin(2 * np.pi * 205 * t + 0.6) * np.exp(-t * 48)
                 + 0.45 * np.sin(2 * np.pi * 430 * t + 1.1) * np.exp(-t * 75)
                 + 0.22 * band_noise(t.size, 500, 2200) * np.exp(-t * 90))
        burst *= 1 - np.exp(-t * 1500)
        start = int(i * count / firings)
        out[(start + np.arange(t.size)) % count] += burst * strength
    return np.tanh(out * 1.3)


def land():
    t = times(0.4)
    drop = np.sin(2 * np.pi * (62 * t + 70 / 22 * (1 - np.exp(-22 * t))))
    return drop * np.exp(-t * 13) + 0.5 * band_noise(t.size, 150, 1400) * np.exp(-t * 28)


def crash():
    t = times(0.9)
    out = 0.9 * np.sin(2 * np.pi * 75 * t) * np.exp(-t * 12)
    for at, level in ((0.0, 1.0), (0.11, 0.55), (0.26, 0.35), (0.42, 0.2)):
        late = np.maximum(t - at, 0)
        hit = (t >= at) * np.exp(-late * 24)
        out += level * hit * band_noise(t.size, 250, 3200)
        for tone in (710, 1130, 1890):
            out += 0.12 * level * hit * np.sin(2 * np.pi * tone * late)
    return out


def chime(notes, gap, seconds):
    t = times(seconds)
    out = np.zeros(t.size)
    for i, note in enumerate(notes):
        late = np.maximum(t - i * gap, 0)
        body = np.sin(2 * np.pi * note * late) + 0.25 * np.sin(4 * np.pi * note * late)
        out += (t >= i * gap) * body * np.exp(-late * 9) * (1 - np.exp(-late * 400))
    # End at exactly zero, so there is no click.
    return out * np.minimum(1, (seconds - t) / 0.05)


def plank():
    """A wooden knock with a short crack."""
    t = times(0.28)
    knock = sum(level * np.sin(2 * np.pi * tone * t) * np.exp(-t * fade)
                for tone, level, fade in ((185, 1.0, 26), (410, 0.6, 38), (760, 0.35, 55)))
    return knock + 0.7 * band_noise(t.size, 700, 4200) * np.exp(-t * 60)


def eruption():
    """A deep thump that opens into a hiss."""
    t = times(1.2)
    thump = np.sin(2 * np.pi * (48 * t + 90 / 18 * (1 - np.exp(-18 * t)))) * np.exp(-t * 5)
    return thump + 0.55 * band_noise(t.size, 120, 1500) * np.exp(-t * 3.2) * np.minimum(t * 40, 1)


def music():
    """Eight quiet bars in D major, the key of the chimes, wrapped to loop.

    A pad carries the chords, a pulse gives drive, and a few high notes repeat
    with gaps, so the loop stays in the background of a ride.
    """
    beat = 60 / 100
    count = round(32 * beat * RATE)
    out = np.zeros(count)

    def add(at, sound):
        np.add.at(out, (int(at * RATE) + np.arange(sound.size)) % count, sound)

    def tone(note, seconds, partials, attack, decay):
        t = times(seconds)
        freq = 440 * 2 ** ((note - 69) / 12)
        wave = sum(level * np.sin(2 * np.pi * freq * (i + 1) * t) for i, level in enumerate(partials))
        fade = np.minimum(1, (seconds - t) / min(0.4, seconds / 3))
        return wave * (1 - np.exp(-t / attack)) * np.exp(-t * decay) * fade

    # Bm7, Gmaj7, D, A, each for two bars, as MIDI notes.
    chords = ((47, (59, 62, 66, 69)), (43, (59, 62, 66, 67)),
              (50, (57, 62, 66, 69)), (45, (57, 61, 64, 69)))
    melody = (3, None, 1, None, 2, None, None, 0, 3, None, 2, None, None, 1, None, None)
    for c, (bass, notes) in enumerate(chords):
        start = c * 8 * beat
        for note in notes:
            for detune in (-0.06, 0.06):
                add(start, 0.1 * tone(note + detune, 8 * beat + 1.2, (1, 0.35, 0.12), 0.6, 0.02))
        for i in range(16):
            level = 0.34 if i % 4 == 0 else 0.2
            add(start + i * beat / 2, level * tone(bass - 12 * (bass > 48), 0.34, (1, 0.5, 0.2), 0.004, 6))
        for i, step in enumerate(melody):
            if step is not None:
                add(start + i * beat / 2, 0.13 * tone(notes[step] + 12, 0.9, (1, 0.2, 0.08), 0.003, 5))
        for i in range(8):
            t = times(0.25)
            kick = np.sin(2 * np.pi * (48 * t + 60 / 30 * (1 - np.exp(-30 * t)))) * np.exp(-t * 16)
            add(start + i * beat, 0.4 * kick * np.minimum(1, (0.25 - t) / 0.02))
            t = times(0.06)
            add(start + (i + 0.5) * beat, 0.05 * band_noise(t.size, 5000, 9000) * np.exp(-t * 70))
    # Half the rate is enough without the highest tones, and half the size.
    spectrum = np.fft.rfft(np.tanh(out))
    freq = np.fft.rfftfreq(count, 1 / RATE)
    return np.fft.irfft(spectrum / (1 + (freq / 8000) ** 12), count)[::2]


def bounce():
    """A springy bed: a low tone that jumps up and quivers."""
    t = times(0.5)
    freq = 95 + 150 * (1 - np.exp(-t * 16)) + 16 * np.sin(2 * np.pi * 17 * t) * np.exp(-t * 7)
    phase = 2 * np.pi * np.cumsum(freq) / RATE
    wave = np.sin(phase) + 0.35 * np.sin(2 * phase) + 0.12 * np.sin(3 * phase)
    return wave * (1 - np.exp(-t / 0.003)) * np.exp(-t * 8) * np.minimum(1, (0.5 - t) / 0.08)


OUT.mkdir(parents=True, exist_ok=True)
save("engine_loop", engine(), 0.7, loop=True)
save("skid_loop", band_noise(RATE * 2, 700, 3000), 0.6, loop=True)
grain = 0.45 + 0.55 * np.abs(band_noise(RATE * 2, 8, 45))
save("roll_loop", band_noise(RATE * 2, 160, 1100) * grain, 0.6, loop=True)
save("land", land(), 0.8)
save("crash", crash(), 0.85)
save("checkpoint", chime((587.33, 880.0), 0.09, 0.6), 0.45)
save("finish", chime((587.33, 739.99, 880.0, 1174.66), 0.11, 1.1), 0.5)
save("trick", chime((880.0, 1174.66, 1479.98), 0.06, 0.55), 0.42)
save("music", music(), 0.6, loop=True, rate=RATE // 2)
save("plank", plank(), 0.5)
save("eruption", eruption(), 0.75)
save("rumble_loop", band_noise(RATE * 2, 38, 190) * (0.7 + 0.3 * np.abs(band_noise(RATE * 2, 3, 9))), 0.7, loop=True)
save("bounce", bounce(), 0.6)
