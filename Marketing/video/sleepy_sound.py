"""The sounds of episode 3. Usage: python3 sleepy_sound.py episode-3.json out.wav"""
import numpy as np

from instruments import *  # noqa: F403


def snore(at, volume=1.0):
    """A rattling breath in, a whistle out."""
    t = ramp(0.75)
    rattle = noise(0.75, 90, 900) * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 27 * t))) * np.sin(np.pi * t / 0.75)
    add(rattle, at, 0.34 * volume)
    add(fade(glide(900, 520, 0.6), 0.12, 0.25), at + 0.95, 0.05 * volume)


def shout(at, seed):
    """Eight small voices at once."""
    for i, note in enumerate((55, 62, 67, 69, 72, 74, 76, 79)):
        add(voice([note, note + 5, note + 2], 0.38 + 0.02 * i), at + 0.015 * ((i * seed) % 5), 0.075, (i - 3.5) / 5)


def beats(start, end):
    for beat in np.arange(np.ceil(start * 2) / 2, end, 0.5):
        add(marimba([48, 55, 53, 55][int(beat * 2) % 4], 0.3), beat, 0.34)
        add(fade(noise(0.04, 5000, 12000), 0.002, 0.035), beat + 0.25, 0.05)


# Asleep, loudly. The bubble pops, he looks, he goes back to sleep.
snore(0.02, 1.2)
pop(T["pop"], 1.4, 0)
add(voice([60, 57], 0.35), T["pop"] + 0.12, 0.14)

for i, at in enumerate((0, 0.4, 0.8)):
    shout(T["shout"][0] + at, i + 1)
    add(fade(glide(150, 60, 0.2), 0.003, 0.12), T["shout"][0] + at, 0.3)

for i, at in enumerate(T["pokes"]):  # squeaky toy
    add(fade(glide(500 + 90 * i, 1100 + 120 * i, 0.12), 0.005, 0.04), at, 0.22)
add(fade(noise(0.09, 500, 7000), 0.001, 0.08), T["slap"], 0.5)
add(fade(glide(1500, 250, 0.4), 0.01, 0.15), T["slap"] + 0.04, 0.12, 0.5)
add(voice([57, 60, 55, 53], 0.7), T["slap"] + 0.25, 0.18)

beats(episode["wrong"][0]["start"] - 0.1, episode["wrong"][1]["clear"])
beats(T["rewind"][1], T["freeze"] - 0.1)
scale = [72, 74, 76, 79, 81]
for group, up in ((episode["wrong"], 0), (episode["right"], 2)):
    for n, move in enumerate(group):
        for i, cell in enumerate(move["cells"]):
            if move["clear"] is None and i == len(move["cells"]) - 1:
                continue
            add(marimba(scale[i] + up + n), move["start"] + i * move["step"], 0.34, (cell % 3 - 1) * 0.35)
        if move["clear"] is not None:
            for i in range(len(move["cells"])):
                pop(move["clear"] + i * 0.05, 1 + i * 0.12, 0.2 * (-1) ** i)
            for i, note in enumerate((84, 88, 91)):
                add(marimba(note + up, 0.7), move["clear"] + 0.04 + i * 0.06, 0.2)

# Silence. One snore, then he notices.
snore(T["alone"] - 0.05)
pop(T["wake"], 1.4, 0)
lonely(T["wake"], T["rewind"][0])
for i in range(3):
    add(fade(np.sin(2 * np.pi * 4300 * ramp(0.035)), 0.005, 0.015), T["wake"] + 0.6 + i * 0.06, 0.05, 0.4)
add(voice([62, 69], 0.4), T["wake"] + 0.42, 0.18)
add(voice([69, 70, 62], 0.6), T["wake"] + 1.5, 0.17)
rewind(*T["rewind"])

# Everyone begs, then holds their breath as one eye opens.
stop = T["freeze"]
add(fade(glide(160, 50, 0.4), 0.003, 0.3), stop, 0.4)
shout(stop + 0.02, 2)
shout(stop + 0.48, 3)
add(marimba(91, 0.4), T["peek"], 0.25)
for i, at in enumerate(np.arange(T["peek"] + 0.3, T["end"] - 0.1, 0.3)):
    add(marimba(96 if i % 2 else 91, 0.1), at, 0.1)

for i, note in enumerate((60, 67, 72, 76, 79, 84)):
    add(marimba(note, 1.8), T["end"] + i * 0.055, 0.26)
pop(T["end"] + 0.6, 0.7, 0)
snore(T["end"] + 0.95, 0.8)

save()
