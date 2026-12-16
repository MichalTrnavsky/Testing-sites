#!/usr/bin/env python3
"""Vygeneruje zvukové efekty a hudbu hry (vlastná syntéza, bez cudzích nahrávok a licencií).

Použitie: python3 tools/make_audio.py   (vyžaduje numpy a ffmpeg)
Výstup: audio/sfx/*.ogg, audio/music/theme.ogg
"""
import subprocess
import tempfile
import wave
from pathlib import Path

import numpy as np

SR = 44100
ROOT = Path(__file__).resolve().parent.parent
rng = np.random.default_rng(7)


def t(d):
    return np.arange(int(SR * d)) / SR


def midi(n):
    return 440.0 * 2 ** ((n - 69) / 12)


def env(n, attack=0.005, decay=6.0):
    x = np.arange(n) / SR
    a = np.clip(x / attack, 0, 1)
    return a * np.exp(-decay * x)


def marimba(freq, dur=0.6, decay=7.0):
    x = t(dur)
    s = (np.sin(2 * np.pi * freq * x)
         + 0.25 * np.sin(2 * np.pi * freq * 4.0 * x) * np.exp(-25 * x)
         + 0.08 * np.sin(2 * np.pi * freq * 9.9 * x) * np.exp(-60 * x))
    return s * env(len(x), 0.003, decay)


def bell(freq, dur=1.2):
    x = t(dur)
    s = (np.sin(2 * np.pi * freq * x) + 0.4 * np.sin(2 * np.pi * freq * 2.76 * x) * np.exp(-4 * x)
         + 0.2 * np.sin(2 * np.pi * freq * 5.4 * x) * np.exp(-8 * x))
    return s * env(len(x), 0.002, 3.5)


def lowpass(s, k=8):
    return np.convolve(s, np.ones(k) / k, mode="same")


def mix(parts, total=None):
    """parts: [(start_s, signal, gain)]"""
    end = max(int(st * SR) + len(sig) for st, sig, _ in parts)
    out = np.zeros(total if total else end)
    for st, sig, g in parts:
        i = int(st * SR)
        n = min(len(sig), len(out) - i)
        out[i:i + n] += sig[:n] * g
    return out


def save(name, s, folder="sfx", peak=0.8):
    s = s / (np.max(np.abs(s)) + 1e-9) * peak
    path = ROOT / "audio" / folder / f"{name}.ogg"
    with tempfile.NamedTemporaryFile(suffix=".wav") as tmp:
        with wave.open(tmp.name, "wb") as w:
            w.setnchannels(1)
            w.setsampwidth(2)
            w.setframerate(SR)
            w.writeframes((s * 32767).astype(np.int16).tobytes())
        subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", tmp.name, "-c:a", "libvorbis",
                        "-q:a", "4", str(path)], check=True)
    print("OK", path.relative_to(ROOT))


def sfx():
    # ťuknutie na tlačidlo – drevený klik
    x = t(0.08)
    save("click", np.sin(2 * np.pi * 1300 * x) * env(len(x), 0.001, 70) + 0.3 * marimba(midi(84), 0.08, 40), peak=0.5)
    # zdvihnutie predmetu
    save("pick", marimba(midi(79), 0.2, 18), peak=0.45)
    # položenie na správne miesto – "plop"
    x = t(0.22)
    f = 220 + 380 * (1 - np.exp(-25 * x))
    save("snap", np.sin(2 * np.pi * np.cumsum(f) / SR) * env(len(x), 0.002, 16), peak=0.7)
    # správne – vzostupné arpeggio
    save("correct", mix([(0, marimba(midi(84)), 1), (0.09, marimba(midi(88)), 1), (0.18, marimba(midi(91), 0.8), 1)]), peak=0.6)
    # nesprávne – jemné, nie trestajúce
    x = t(0.35)
    f = 330 - 90 * x / 0.35
    s = np.sin(2 * np.pi * np.cumsum(f) / SR) * env(len(x), 0.01, 7)
    save("wrong", lowpass(s + 0.3 * np.sin(2 * np.pi * np.cumsum(f * 2) / SR) * env(len(x), 0.01, 9), 12), peak=0.45)
    # prasknutie balónika
    x = t(0.12)
    noise = rng.standard_normal(len(x)) * env(len(x), 0.0005, 45)
    save("pop", noise + 0.6 * np.sin(2 * np.pi * np.cumsum(500 - 2500 * x) / SR) * env(len(x), 0.001, 30), peak=0.7)
    # otočenie kartičky
    x = t(0.16)
    noise = lowpass(rng.standard_normal(len(x)), 6) * np.sin(np.pi * x / 0.16) ** 2
    save("flip", noise, peak=0.35)
    # vyfarbenie – mäkké "pľas"
    x = t(0.2)
    noise = lowpass(rng.standard_normal(len(x)), 20) * env(len(x), 0.003, 20)
    save("splat", noise + 0.5 * np.sin(2 * np.pi * np.cumsum(180 + 120 * x) / SR) * env(len(x), 0.003, 20), peak=0.6)
    # krok v bludisku
    save("step", marimba(midi(72), 0.12, 30), peak=0.3)
    # dokončenie úrovne – fanfára
    notes = [(0, 72), (0.12, 76), (0.24, 79), (0.38, 84)]
    parts = [(st, marimba(midi(n), 0.9, 4), 1) for st, n in notes]
    parts += [(0.38, bell(midi(n), 1.6), 0.5) for n in (72, 76, 79)]
    save("fanfare", mix(parts), peak=0.7)
    # nová nálepka – trblietky
    parts = [(i * 0.05, bell(midi(n), 0.9), 0.6) for i, n in enumerate([88, 91, 96, 100, 103, 108])]
    save("sparkle", mix(parts), peak=0.55)


def music():
    bpm = 100
    beat = 60 / bpm
    melody = [  # (midi, dĺžka v dobách)
        (76, 1), (79, 1), (76, 1), (72, 1),
        (72, 1), (76, 1), (81, 1.5), (79, 0.5),
        (77, 1), (81, 1), (77, 1), (72, 1),
        (74, 1), (79, 1), (83, 1), (79, 1),
        (79, .5), (81, .5), (79, 1), (76, 1), (72, 1),
        (76, 1), (81, 1), (79, 1), (76, 1),
        (77, 1), (76, 1), (74, 1), (72, 1),
        (74, 1.5), (71, .5), (74, 1), (79, 1),
    ]
    chords = [(48, [60, 64, 67]), (45, [57, 60, 64]), (41, [57, 60, 65]), (43, [55, 59, 62])] * 2
    bars = len(chords)
    total = int(bars * 4 * beat * SR)
    parts = []
    pos = 0.0
    for n, d in melody:
        parts.append((pos, marimba(midi(n), 0.9, 5), 0.55))
        pos += d * beat
    for b, (bass, tri) in enumerate(chords):
        st = b * 4 * beat
        for k in (0, 2):
            parts.append((st + k * beat, np.sin(2 * np.pi * midi(bass) * t(1.0)) * env(SR, 0.01, 3), 0.45))
        for k in (1, 3):
            for nn in tri:
                parts.append((st + k * beat, marimba(midi(nn), 0.5, 9), 0.13))
        # jemný šuchot na každú polodobu
        for k in range(8):
            x = t(0.05)
            parts.append((st + k * beat / 2, lowpass(rng.standard_normal(len(x)), 3) * env(len(x), 0.001, 80), 0.04))
    out = np.zeros(total + SR * 2)
    for st, sig, g in parts:
        i = int(st * SR)
        out[i:i + len(sig)] += sig * g
    # doznievanie za koncom slučky prelej na začiatok, aby slučka nadväzovala
    tail = out[total:]
    out = out[:total]
    out[:len(tail)] += tail
    loop = np.concatenate([out, out])
    save("theme", loop, folder="music", peak=0.5)


if __name__ == "__main__":
    sfx()
    music()
