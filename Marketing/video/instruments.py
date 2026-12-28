"""Instruments for the story episodes, made from plain tones and noise."""
import json
import sys
import wave

import numpy as np

RATE = 48000
episode = json.load(open(sys.argv[1]))
T = episode["times"]
mix = np.zeros((int(T["total"] * RATE), 2))
rng = np.random.default_rng(1)


def ramp(n):
    return np.arange(int(n * RATE)) / RATE


def add(sound, at, volume=1.0, pan=0.0):
    i = max(0, int(at * RATE))
    sound = sound[: len(mix) - i]
    mix[i:i + len(sound), 0] += sound * volume * min(1, 1 - pan)
    mix[i:i + len(sound), 1] += sound * volume * min(1, 1 + pan)


def hz(note):  # MIDI number
    return 440 * 2 ** ((note - 69) / 12)


def marimba(note, length=0.5):
    t, f = ramp(length), hz(note)
    tone = np.sin(2 * np.pi * f * t) + 0.35 * np.sin(2 * np.pi * 4 * f * t) * np.exp(-30 * t)
    return tone * np.exp(-8 * t) * np.minimum(1, t / 0.003)


def glide(start, end, length, shape=1.0):
    t = ramp(length)
    f = start * (end / start) ** ((t / length) ** shape)
    return np.sin(2 * np.pi * np.cumsum(f) / RATE)


def fade(sound, attack=0.02, release=0.05):
    t = np.arange(len(sound)) / RATE
    return sound * np.minimum(1, t / attack) * np.minimum(1, (len(sound) / RATE - t) / release)


def noise(length, low, high):
    n = int(length * RATE)
    spectrum = np.fft.rfft(rng.normal(size=n))
    f = np.fft.rfftfreq(n, 1 / RATE)
    spectrum[(f < low) | (f > high)] = 0
    sound = np.fft.irfft(spectrum, n)
    return sound / np.abs(sound).max()


def voice(notes, length):
    """A tiny sung voice with vibrato, sliding along the given notes."""
    t = ramp(length)
    f = hz(np.interp(t / length, np.linspace(0, 1, len(notes)), notes)) * (1 + 0.015 * np.sin(2 * np.pi * 7 * t))
    phase = 2 * np.pi * np.cumsum(f) / RATE
    return fade(np.sin(phase) + 0.4 * np.sin(2 * phase) + 0.15 * np.sin(3 * phase), 0.03, 0.09)


def pop(at, pitch, pan):
    add(fade(glide(280 * pitch, 900 * pitch, 0.09), 0.004, 0.03), at, 0.2, pan)


def lonely(start, end):
    wind = noise(end - start, 150, 700) * (0.6 + 0.4 * np.sin(2 * np.pi * 0.5 * ramp(end - start)))
    add(fade(wind, 0.25, 0.2), start, 0.09)


def rewind(start, end):
    length = end - start
    wobble = 0.6 + 0.4 * np.sign(np.sin(2 * np.pi * 26 * ramp(length)))
    add(fade(glide(300, 2400, length) * wobble), start, 0.13)
    add(fade(noise(length, 1200, 6000)), start, 0.1)


def save():
    global mix
    mix = np.tanh(mix * 1.5)
    mix *= 0.84 / np.abs(mix).max()  # leaves headroom, so nothing distorts
    with wave.open(sys.argv[2], "wb") as out:
        out.setnchannels(2)
        out.setsampwidth(2)
        out.setframerate(RATE)
        out.writeframes((mix * 32767).astype("<i2").tobytes())
