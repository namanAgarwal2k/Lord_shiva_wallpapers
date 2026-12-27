#!/usr/bin/env python3
"""Sanity-check meditation WAV loops: peak, DC offset, and seam continuity."""

from __future__ import annotations

import math
import struct
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AUDIO = ROOT / "assets" / "audio"
PEAK_LIMIT = 10 ** (-6.0 / 20.0) + 1e-4


def read_samples(path: Path) -> tuple[int, list[float]]:
    with wave.open(str(path), "r") as wav:
        assert wav.getnchannels() == 1, path
        assert wav.getsampwidth() == 2, path
        rate = wav.getframerate()
        raw = wav.readframes(wav.getnframes())
    samples = [struct.unpack_from("<h", raw, i)[0] / 32767.0 for i in range(0, len(raw), 2)]
    return rate, samples


def check(path: Path) -> None:
    rate, samples = read_samples(path)
    peak = max(abs(s) for s in samples)
    dc = abs(sum(samples) / len(samples))
    seam = abs(samples[0] - samples[-1])
    # The wrap-around step should match a normal adjacent step, not jump.
    step = abs(samples[1] - samples[0])
    print(f"{path.name}: peak={peak:.4f} dc={dc:.6f} seam={seam:.5f} step={step:.5f} rate={rate}")
    if peak > PEAK_LIMIT:
        raise SystemExit(f"{path.name} peak {peak:.4f} exceeds -6 dBFS")
    if dc > 0.01:
        raise SystemExit(f"{path.name} DC offset {dc:.5f} is too high")
    if path.name != "temple_bell.wav" and seam > max(0.04, step * 1.8):
        raise SystemExit(f"{path.name} loop seam {seam:.5f} is discontinuous")
    if path.name == "temple_bell.wav":
        attack = samples[: int(rate * 0.04)]
        if max(abs(s) for s in attack) > 0.18:
            raise SystemExit("temple_bell attack is too sharp")
        if abs(samples[-1]) > 0.02:
            raise SystemExit("temple_bell tail does not fade out")


def main() -> None:
    files = sorted(AUDIO.glob("*.wav"))
    if len(files) < 4:
        raise SystemExit("expected four meditation wav files")
    for path in files:
        check(path)
    print("audio loops ok")


if __name__ == "__main__":
    main()
