#!/usr/bin/env python3
"""Replace CarpatInk's ten weather scenes in the checked-in grayscale atlas.

Requires ffmpeg on PATH. The font and icon sprites elsewhere in sheet.gray are
preserved byte-for-byte. The master illustration is original artwork based on
a user-provided photograph of Brașov; the photograph is not distributed.
"""

from __future__ import annotations

import re
import subprocess
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
PLUGIN = ROOT / "koreader/plugins/brasov.koplugin"
SOURCE = ROOT / "assets/art/black-church-master.png"
CLOUD_SOURCE = ROOT / "assets/art/black-church-overcast.png"
WIDTH, HEIGHT = 550, 219


def grayscale_source(path: Path) -> bytes:
    result = subprocess.run(
        [
            "ffmpeg", "-v", "error", "-i", str(path), "-vf",
            f"scale={WIDTH}:{HEIGHT}:flags=lanczos,format=gray",
            "-frames:v", "1", "-f", "rawvideo", "-pix_fmt", "gray", "-",
        ],
        check=True,
        capture_output=True,
    )
    assert len(result.stdout) == WIDTH * HEIGHT, "Unexpected scene dimensions"
    return result.stdout


def scene(source: bytes, clouds: bytes, kind: str, night: bool) -> bytes:
    px = bytearray(source)

    def at(x: int, y: int) -> int:
        return y * WIDTH + x

    def blend(x: int, y: int, color: int, strength: float = 1.0) -> None:
        if 0 <= x < WIDTH and 0 <= y < HEIGHT:
            index = at(x, y)
            px[index] = round(px[index] * (1 - strength) + color * strength)

    if night:
        for y in range(HEIGHT):
            for x in range(WIDTH):
                index = at(x, y)
                value = source[index]
                px[index] = 45 if y < 115 and value > 235 else round(28 + value * 0.64)
        if kind == "fair":
            for y in range(14, 53):
                for x in range(57, 96):
                    if (x - 76) ** 2 + (y - 33) ** 2 <= 17 ** 2 and source[at(x, y)] > 235:
                        blend(x, y, 229)
                    if (x - 84) ** 2 + (y - 29) ** 2 <= 14 ** 2 and source[at(x, y)] > 235:
                        blend(x, y, 45)
            for x, y in [(18, 19), (37, 54), (119, 18), (145, 52), (269, 12)]:
                if source[at(x, y)] > 235:
                    blend(x, y, 230)

    if kind in {"cloud", "wet", "snow", "fog"}:
        # Composite the generated cloud study only over the original pale sky.
        # The church, city and mountain always come from the same master image.
        for y in range(min(170, HEIGHT)):
            for x in range(WIDTH):
                index = at(x, y)
                if source[index] > 235:
                    value = clouds[index]
                    px[index] = round(26 + value * 0.52) if night else value

    if kind == "fog":
        for y in range(99, HEIGHT):
            strength = min(0.39, 0.09 + (y - 99) / 400)
            if y % 37 < 8:
                strength += 0.08
            for x in range(WIDTH):
                blend(x, y, 215 if not night else 140, strength)

    if kind in {"wet", "snow"}:
        seed = 937
        for _ in range(125 if kind == "snow" else 90):
            seed = (seed * 1664525 + 1013904223) & 0xFFFFFFFF
            x = seed % WIDTH
            seed = (seed * 1664525 + 1013904223) & 0xFFFFFFFF
            y = seed % HEIGHT
            contrast = 25 if px[at(x, y)] > 145 else 240
            if kind == "snow":
                for dx, dy in [(0, 0), (1, 0), (0, 1)]:
                    blend(x + dx, y + dy, contrast)
            else:
                for n in range(5):
                    blend(x - n // 2, y + n, contrast)

    # Match the 16-level grayscale atlas and the Kindle panel's tonal range.
    return bytes(min(255, ((value + 8) // 17) * 17) for value in px)


def main() -> None:
    atlas = (PLUGIN / "atlas.lua").read_text()
    match = re.search(r"width=(\d+),height=(\d+)", atlas)
    assert match, "Atlas dimensions missing"
    sheet_width, sheet_height = map(int, match.groups())
    path = PLUGIN / "sheet.gray"
    sheet = bytearray(path.read_bytes())
    assert len(sheet) == sheet_width * sheet_height, "Atlas pixel count mismatch"
    source = grayscale_source(SOURCE)
    clouds = grayscale_source(CLOUD_SOURCE)

    for kind in ("fair", "cloud", "wet", "snow", "fog"):
        for night in (False, True):
            key = f"scene{kind}{'n' if night else 'd'}"
            match = re.search(rf'\["{key}"\]=\{{(\d+),(\d+),(\d+),(\d+)\}}', atlas)
            assert match, f"Missing {key} sprite"
            left, top, width, height = map(int, match.groups())
            assert (width, height) == (WIDTH, HEIGHT)
            pixels = scene(source, clouds, kind, night)
            for row in range(HEIGHT):
                start = (top + row) * sheet_width + left
                sheet[start:start + WIDTH] = pixels[row * WIDTH:(row + 1) * WIDTH]

    path.write_bytes(sheet)
    print("Updated ten 550 × 219 grayscale weather scenes")


if __name__ == "__main__":
    main()
