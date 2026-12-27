#!/usr/bin/env python3
"""Generate seamless, warm meditation loops for Japa & Mantra."""

from __future__ import annotations

import math
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AUDIO = ROOT / "assets" / "audio"
RATE = 22050
PEAK = 10 ** (-6.0 / 20.0)  # -6 dBFS


def write_wav(path: Path, samples: list[float]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(path), "w") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(RATE)
        frames = bytearray()
        for sample in samples:
            val = int(max(-1.0, min(1.0, sample)) * 32767)
            frames += struct.pack("<h", val)
        wav.writeframes(frames)


def normalize(samples: list[float], peak: float = PEAK) -> list[float]:
    mean = sum(samples) / len(samples)
    centered = [s - mean for s in samples]
    current = max(abs(s) for s in centered) or 1.0
    scale = peak / current
    return [s * scale for s in centered]


def seamless_drone(seconds: float, partials: list[tuple[float, float]]) -> list[float]:
    n = int(RATE * seconds)
    out = [0.0] * n
    for freq, amp in partials:
        # Snap each partial to an integer cycle count so the loop seam is continuous.
        cycles = max(1, round(freq * seconds))
        snapped = cycles / seconds
        for i in range(n):
            out[i] += amp * math.sin(2 * math.pi * snapped * i / RATE)
    return normalize(out)


def temple_bell(seconds: float = 8.0) -> list[float]:
    n = int(RATE * seconds)
    out = [0.0] * n
    # Soft singing-bowl partials, no clicky attack.
    partials = (
        (220.0, 0.55, 1.8),
        (441.0, 0.28, 2.4),
        (554.0, 0.16, 2.8),
        (882.0, 0.08, 3.4),
    )
    attack = int(RATE * 0.12)
    for i in range(n):
        t = i / RATE
        env_attack = 0.5 - 0.5 * math.cos(math.pi * min(1.0, i / attack))
        sample = 0.0
        for freq, amp, decay in partials:
            sample += amp * math.sin(2 * math.pi * freq * t) * math.exp(-decay * t)
        out[i] = sample * env_attack
    # Leave a quiet tail so a loop restart does not click.
    fade_n = int(RATE * 0.35)
    for i in range(fade_n):
        out[n - fade_n + i] *= 1.0 - (i / fade_n)
    return normalize(out, peak=PEAK * 0.92)


def main() -> None:
    write_wav(
        AUDIO / "om_namah_shivaya.wav",
        seamless_drone(8.0, [(138.625, 0.62), (207.625, 0.28), (277.125, 0.16)]),
    )
    write_wav(
        AUDIO / "mahamrityunjaya.wav",
        seamless_drone(8.0, [(136.5, 0.58), (204.75, 0.26), (273.0, 0.18), (409.5, 0.06)]),
    )
    write_wav(
        AUDIO / "himalayan_tanpura.wav",
        seamless_drone(8.0, [(130.75, 0.50), (196.0, 0.30), (261.5, 0.16), (392.0, 0.07)]),
    )
    write_wav(AUDIO / "temple_bell.wav", temple_bell())
    print("wrote", AUDIO)


if __name__ == "__main__":
    main()
