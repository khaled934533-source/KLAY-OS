#!/usr/bin/env python3
"""Generate KLAY's monochrome Android boot animation using only Python stdlib."""
from __future__ import annotations

import argparse
import math
import struct
import tempfile
import zlib
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

WIDTH, HEIGHT, FPS, FRAME_COUNT = 480, 960, 24, 24
GLYPHS = {
    "K": ("10001", "10010", "10100", "11000", "10100", "10010", "10001"),
    "L": ("10000", "10000", "10000", "10000", "10000", "10000", "11111"),
    "A": ("01110", "10001", "10001", "11111", "10001", "10001", "10001"),
    "Y": ("10001", "10001", "01010", "00100", "00100", "00100", "00100"),
    "O": ("01110", "10001", "10001", "10001", "10001", "10001", "01110"),
    "S": ("01111", "10000", "10000", "01110", "00001", "00001", "11110"),
}

def put(buf: bytearray, x: int, y: int, color: tuple[int, int, int]) -> None:
    if 0 <= x < WIDTH and 0 <= y < HEIGHT:
        i = (y * WIDTH + x) * 4
        buf[i:i + 4] = bytes((*color, 255))

def line(buf: bytearray, x0: int, y0: int, x1: int, y1: int,
         color: tuple[int, int, int], thickness: int = 1) -> None:
    dx, sx = abs(x1 - x0), 1 if x0 < x1 else -1
    dy, sy = -abs(y1 - y0), 1 if y0 < y1 else -1
    err = dx + dy
    while True:
        radius = thickness // 2
        for oy in range(-radius, radius + 1):
            for ox in range(-radius, radius + 1):
                put(buf, x0 + ox, y0 + oy, color)
        if x0 == x1 and y0 == y1:
            break
        e2 = 2 * err
        if e2 >= dy:
            err += dy
            x0 += sx
        if e2 <= dx:
            err += dx
            y0 += sy

def circle(buf: bytearray, cx: int, cy: int, radius: int,
           color: tuple[int, int, int], thickness: int = 1) -> None:
    points = max(180, int(2 * math.pi * radius * 1.5))
    for i in range(points):
        a = 2 * math.pi * i / points
        x = round(cx + radius * math.cos(a))
        y = round(cy + radius * math.sin(a))
        for t in range(thickness):
            put(buf, x + round(t * math.cos(a)), y + round(t * math.sin(a)), color)

def arc(buf: bytearray, cx: int, cy: int, radius: int, start: float,
        sweep: float, color: tuple[int, int, int], thickness: int = 3) -> None:
    points = max(2, int(abs(sweep) * radius / 2))
    previous = None
    for i in range(points + 1):
        a = start + sweep * i / points
        point = (round(cx + radius * math.cos(a)), round(cy + radius * math.sin(a)))
        if previous is not None:
            line(buf, *previous, *point, color, thickness)
        previous = point

def text_width(value: str, scale: int, spacing: int) -> int:
    return len(value) * 5 * scale + max(0, len(value) - 1) * spacing

def draw_text(buf: bytearray, value: str, y: int, scale: int,
              color: tuple[int, int, int], spacing: int) -> None:
    x = (WIDTH - text_width(value, scale, spacing)) // 2
    for char in value:
        glyph = GLYPHS[char]
        for row, bits in enumerate(glyph):
            for col, bit in enumerate(bits):
                if bit == "1":
                    for oy in range(scale):
                        for ox in range(scale):
                            put(buf, x + col * scale + ox, y + row * scale + oy, color)
        x += 5 * scale + spacing

def png_bytes(buf: bytearray) -> bytes:
    raw = b"".join(b"\x00" + bytes(buf[y * WIDTH * 4:(y + 1) * WIDTH * 4])
                   for y in range(HEIGHT))
    def chunk(kind: bytes, data: bytes) -> bytes:
        body = kind + data
        return struct.pack(">I", len(data)) + body + struct.pack(">I", zlib.crc32(body) & 0xffffffff)
    return (b"\x89PNG\r\n\x1a\n"
            + chunk(b"IHDR", struct.pack(">2I5B", WIDTH, HEIGHT, 8, 6, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(raw, 9))
            + chunk(b"IEND", b""))

def render_frame(index: int) -> bytes:
    buf = bytearray(WIDTH * HEIGHT * 4)
    for i in range(0, len(buf), 4):
        buf[i:i + 4] = b"\x05\x05\x05\xff"
    cx, cy, radius = WIDTH // 2, HEIGHT // 2 - 10, 150
    circle(buf, cx, cy, radius, (38, 38, 38), 2)
    circle(buf, cx, cy, radius - 9, (18, 18, 18), 1)
    arc(buf, cx, cy, radius, -math.pi / 2 + index * (2 * math.pi / FRAME_COUNT),
        math.pi * 1.15, (225, 225, 225), 3)
    angle = -math.pi / 2 + index * (2 * math.pi / FRAME_COUNT)
    dot_x = round(cx + radius * math.cos(angle))
    dot_y = round(cy + radius * math.sin(angle))
    circle(buf, dot_x, dot_y, 3, (255, 255, 255), 2)
    draw_text(buf, "KLAY", cy - 45, 12, (248, 248, 248), 9)
    draw_text(buf, "OS", cy + 55, 6, (155, 155, 155), 12)
    return png_bytes(buf)

def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    args.output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="klay-boot-") as temp:
        root = Path(temp)
        part = root / "part0"
        part.mkdir()
        (root / "desc.txt").write_text(f"{WIDTH} {HEIGHT} {FPS}\np 0 0 part0\n", encoding="utf-8")
        for frame in range(FRAME_COUNT):
            (part / f"{frame:05d}.png").write_bytes(render_frame(frame))
        with ZipFile(args.output, "w", ZIP_DEFLATED, compresslevel=9) as archive:
            archive.write(root / "desc.txt", "desc.txt")
            for frame in sorted(part.glob("*.png")):
                archive.write(frame, f"part0/{frame.name}")
    print(f"Generated {FRAME_COUNT}-frame KLAY boot animation: {args.output}")

if __name__ == "__main__":
    main()
