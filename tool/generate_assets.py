#!/usr/bin/env python3
"""Regenerates the sound effects and Lottie animations bundled with the app.

Everything is synthesised here, so the assets carry no third-party licence.
Usage: python3 tool/generate_assets.py   (requires numpy)
"""
import json
import pathlib
import wave

import numpy as np

ROOT = pathlib.Path(__file__).resolve().parent.parent / "assets"
RATE = 22050


# --- Sounds -----------------------------------------------------------------
def tone(freq, seconds, end_freq=None, decay=6.0, harmonics=(1.0, 0.3, 0.1)):
    t = np.linspace(0, seconds, int(RATE * seconds), endpoint=False)
    sweep = np.linspace(freq, end_freq or freq, t.size)
    phase = 2 * np.pi * np.cumsum(sweep) / RATE
    signal = sum(a * np.sin(phase * (i + 1)) for i, a in enumerate(harmonics))
    attack = np.minimum(1, t / 0.004)
    release = np.minimum(1, (seconds - t) / 0.01)
    return signal * attack * release * np.exp(-decay * t / seconds)


def sequence(*notes, overlap=0.5):
    step = [int(len(n) * (1 - overlap)) for n in notes]
    out = np.zeros(sum(step[:-1]) + len(notes[-1]) + max(map(len, notes)))
    pos = 0
    for note, s in zip(notes, step):
        out[pos:pos + len(note)] += note
        pos += s
    return np.trim_zeros(out, "b")


def save_sound(name, signal):
    pcm = (signal / np.abs(signal).max() * 0.8 * 32767).astype("<i2")
    with wave.open(str(ROOT / "sounds" / f"{name}.wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(RATE)
        f.writeframes(pcm.tobytes())


SOUNDS = {
    "tap": tone(880, 0.06),
    "slide": tone(1400, 0.025, harmonics=(1.0,)),
    "increment": tone(660, 0.08, 880),
    "decrement": tone(660, 0.08, 490),
    "calculate": tone(330, 0.35, 990, decay=3),
    "success": sequence(*(tone(f, 0.28, decay=5) for f in (523, 659, 784, 1047))),
    "warning": sequence(tone(440, 0.22), tone(349, 0.3)),
    "launch": sequence(*(tone(f, 0.4, decay=4) for f in (392, 523, 659))),
}


# --- Lottie -----------------------------------------------------------------
SIZE, FRAMES = 200, 120
PINK, CYAN, GREEN = [0.92, 0.08, 0.33, 1], [0, 0.85, 1, 1], [0.14, 0.85, 0.46, 1]
RED, WHITE = [1, 0.23, 0.19, 1], [1, 1, 1, 1]


def static(value):
    return {"a": 0, "k": value}


def keyed(*frames):
    """frames: (time, [values]); eased between each pair."""
    ease = {"i": {"x": [0.4], "y": [1]}, "o": {"x": [0.6], "y": [0]}}
    keys = [{"t": t, "s": v, **ease} for t, v in frames]
    keys[-1] = {"t": frames[-1][0], "s": frames[-1][1]}
    return {"a": 1, "k": keys}


def layer(index, shapes, position, anchor=(0, 0), scale=None, rotation=None, opacity=None):
    return {
        "ddd": 0, "ind": index, "ty": 4, "nm": f"layer{index}", "sr": 1,
        "ks": {
            "o": opacity or static(100), "r": rotation or static(0),
            "p": static([*position, 0]), "a": static([*anchor, 0]),
            "s": scale or static([100, 100, 100]),
        },
        "ao": 0, "ip": 0, "op": FRAMES, "st": 0, "bm": 0,
        "shapes": [{"ty": "gr", "nm": "g", "it": [
            *shapes,
            {"ty": "tr", "p": static([0, 0]), "a": static([0, 0]), "s": static([100, 100]),
             "r": static(0), "o": static(100), "sk": static(0), "sa": static(0)},
        ]}],
    }


def rect(w, h, r):
    return {"ty": "rc", "d": 1, "s": static([w, h]), "p": static([0, 0]), "r": static(r)}


def ellipse(d):
    return {"ty": "el", "d": 1, "s": static([d, d]), "p": static([0, 0])}


def fill(color, opacity=100):
    return {"ty": "fl", "c": static(color), "o": static(opacity), "r": 1}


def save_lottie(name, layers):
    doc = {"v": "5.7.4", "fr": 30, "ip": 0, "op": FRAMES, "w": SIZE, "h": SIZE,
           "nm": name, "ddd": 0, "assets": [], "layers": layers}
    path = ROOT / "animations" / f"{name}.json"
    path.write_text(json.dumps(doc, separators=(",", ":")) + "\n")


def empty_history():
    layers = []
    for i, (height, color) in enumerate([(50, CYAN), (85, GREEN), (65, PINK), (110, CYAN)]):
        start = i * 8
        grow = keyed((start, [100, 15, 100]), (start + 30, [100, 100, 100]),
                     (90, [100, 100, 100]), (FRAMES - 1, [100, 15, 100]))
        layers.append(layer(i + 1, [rect(22, height, 8), fill(color)],
                            (49 + i * 34, 160), anchor=(0, height / 2), scale=grow))
    pulse = keyed((0, [85, 85, 100]), (60, [100, 100, 100]), (FRAMES - 1, [85, 85, 100]))
    layers.append(layer(5, [ellipse(190), fill(PINK, 12)], (100, 100), scale=pulse))
    save_lottie("empty_history", layers)


def error():
    shake = keyed((0, [0]), (10, [-8]), (20, [8]), (30, [-5]), (40, [0]), (FRAMES - 1, [0]))
    pulse = keyed((0, [90, 90, 100]), (60, [100, 100, 100]), (FRAMES - 1, [90, 90, 100]))
    save_lottie("error", [
        layer(1, [rect(14, 56, 7), fill(WHITE)], (100, 86), rotation=shake),
        layer(2, [ellipse(16), fill(WHITE)], (100, 134)),
        layer(3, [ellipse(130), fill(RED)], (100, 100)),
        layer(4, [ellipse(190), fill(RED, 18)], (100, 100), scale=pulse),
    ])


if __name__ == "__main__":
    for folder in ("sounds", "animations"):
        (ROOT / folder).mkdir(parents=True, exist_ok=True)
    for sound_name, samples in SOUNDS.items():
        save_sound(sound_name, samples)
    empty_history()
    error()
