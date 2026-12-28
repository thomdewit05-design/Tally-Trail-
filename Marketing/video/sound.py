"""The sounds of episode 2. Usage: python3 sound.py episode-2.json out.wav"""
import numpy as np

from instruments import *  # noqa: F403

# Alone in the dark: wind and a small sob; a bass note pulls you in at once.
add(fade(glide(110, 55, 0.7), 0.005, 0.4), 0, 0.4)
lonely(0, T["rewind1"][0])
add(voice([79, 81, 76], 0.45), 0.42, 0.17)
add(voice([76, 77, 71], 0.55), 1.15, 0.17)
rewind(*T["rewind1"])

# Every tile a higher note, every finished path a cheer.
scale = [72, 74, 76, 79, 81, 84, 86]
for group, up in ((episode["wrong"], 0), (episode["right"], 2)):
    for n, move in enumerate(group):
        for i, cell in enumerate(move["cells"]):
            if move["clear"] is None and i == len(move["cells"]) - 1:
                continue
            pan = (cell % episode["size"] - 1) * 0.35
            add(marimba(scale[i] + up + n), move["start"] + i * move["step"], 0.34, pan)
        if move["clear"] is not None:
            for i in range(len(move["cells"])):
                pop(move["clear"] + i * 0.05, 1 + i * 0.12, 0.2 * (-1) ** i)
            for i, note in enumerate((84, 88, 91)):
                add(marimba(note + up, 0.7), move["clear"] + 0.04 + i * 0.06, 0.2)

# A light bounce under the happy parts: 120 beats a minute, like the digits.
for start, end in ((T["rewind1"][1], T["sad"] - 0.4), (T["rewind2"][1], T["freeze"] - 0.1)):
    for beat in np.arange(np.ceil(start * 2) / 2, end, 0.5):
        low = [48, 55, 53, 55][int(beat * 2) % 4]
        add(marimba(low, 0.3), beat, 0.34)
        add(fade(noise(0.04, 5000, 12000), 0.002, 0.035), beat + 0.25, 0.05)

# Oh no: the music sinks, a cricket, two small cries that never meet.
add(fade(glide(420, 90, 0.55), 0.01, 0.15), T["sad"] - 0.15, 0.26)
lonely(T["sad"] + 0.2, T["rewind2"][0])
for start in (0.45, 0.75):
    for i in range(3):
        add(fade(np.sin(2 * np.pi * 4300 * ramp(0.035)), 0.005, 0.015), T["sad"] + start + i * 0.06, 0.05, 0.4)
add(voice([79, 84, 81], 0.4), T["sad"] + 0.95, 0.17, -0.5)
add(voice([55, 60, 57], 0.45), T["sad"] + 1.35, 0.2, 0.5)
add(voice([77, 78, 71], 0.55), T["sad"] + 1.85, 0.16)
rewind(*T["rewind2"])

# Drum roll into the frozen moment, then a clock.
stop = T["freeze"]
hits = np.arange(stop - 1.1, stop - 0.02, 0.045)
for i, at in enumerate(hits):
    add(fade(noise(0.05, 150, 2500), 0.002, 0.04), at, 0.05 + 0.13 * i / len(hits))
add(fade(glide(160, 50, 0.4), 0.003, 0.3), stop, 0.5)
for i, at in enumerate(np.arange(stop + 0.5, T["end"] - 0.1, 0.5)):
    add(fade(noise(0.02, 1800, 5000), 0.001, 0.015), at, 0.22)
    add(marimba(96 if i % 2 else 91, 0.1), at, 0.1)

# The end card: a bright chord, and the little one says hello.
for i, note in enumerate((60, 67, 72, 76, 79, 84)):
    add(marimba(note, 1.8), T["end"] + i * 0.055, 0.26)
pop(T["end"] + 0.55, 1.3, 0.1)
add(voice([79, 86], 0.16), T["end"] + 1.0, 0.17)
add(voice([81, 88, 84], 0.32), T["end"] + 1.22, 0.17)

save()
