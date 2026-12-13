#!/usr/bin/env python3
"""Create KLAY's default monochrome Android wallpaper using Python stdlib only."""
from __future__ import annotations

import argparse
import math
import struct
import zlib
from pathlib import Path

WIDTH, HEIGHT = 1080, 2400
GLYPHS = {
    "K": ("10001", "10010", "10100", "11000", "10100", "10010", "10001"),
    "L": ("10000", "10000", "10000", "10000", "10000", "10000", "11111"),
    "A": ("01110", "10001", "10001", "11111", "10001", "10001", "10001"),
    "Y": ("10001", "10001", "01010", "00100", "00100", "00100", "00100"),
    "O": ("01110", "10001", "10001", "10001", "10001", "10001", "01110"),
    "S": ("01111", "10000", "10000", "01110", "00001", "00001", "11110"),
}

def pixel(buf: bytearray, x: int, y: int, color: tuple[int, int, int]) -> None:
    if 0 <= x < WIDTH and 0 <= y < HEIGHT:
        i = (y * WIDTH + x) * 3
        buf[i:i + 3] = bytes(color)

def line(buf: bytearray, x0: int, y0: int, x1: int, y1: int,
         color: tuple[int, int, int], thickness: int = 2) -> None:
    dx, sx = abs(x1 - x0), 1 if x0 < x1 else -1
    dy, sy = -abs(y1 - y0), 1 if y0 < y1 else -1
    err = dx + dy
    while True:
        r = thickness // 2
        for oy in range(-r, r + 1):
            for ox in range(-r, r + 1):
                pixel(buf, x0 + ox, y0 + oy, color)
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
           color: tuple[int, int, int], thickness: int = 2) -> None:
    count = max(240, int(2 * math.pi * radius * 1.2))
    for i in range(count):
        angle = 2 * math.pi * i / count
        x = round(cx + radius * math.cos(angle))
        y = round(cy + radius * math.sin(angle))
        for t in range(thickness):
            pixel(buf, x + round(t * math.cos(angle)), y + round(t * math.sin(angle)), color)

def arc(buf: bytearray, cx: int, cy: int, radius: int, start: float,
        sweep: float, color: tuple[int, int, int], thickness: int = 5) -> None:
    count = max(2, int(abs(sweep) * radius / 2))
    prev = None
    for i in range(count + 1):
        angle = start + sweep * i / count
        point = (round(cx + radius * math.cos(angle)), round(cy + radius * math.sin(angle)))
        if prev is not None:
            line(buf, *prev, *point, color, thickness)
        prev = point

def draw_text(buf: bytearray, value: str, y: int, scale: int,
              color: tuple[int, int, int], spacing: int) -> None:
    total_width = len(value) * 5 * scale + (len(value) - 1) * spacing
    x = (WIDTH - total_width) // 2
    for char in value:
        for row, bits in enumerate(GLYPHS[char]):
            for col, bit in enumerate(bits):
                if bit == "1":
                    for oy in range(scale):
                        for ox in range(scale):
                            pixel(buf, x + col * scale + ox, y + row * scale + oy, color)
        x += 5 * scale + spacing

def encode_png(buf: bytearray) -> bytes:
    raw = b"".join(b"\x00" + bytes(buf[y * WIDTH * 3:(y + 1) * WIDTH * 3])
                   for y in range(HEIGHT))
    def chunk(kind: bytes, data: bytes) -> bytes:
        payload = kind + data
        return struct.pack(">I", len(data)) + payload + struct.pack(">I", zlib.crc32(payload) & 0xffffffff)
    return (b"\x89PNG\r\n\x1a\n"
            + chunk(b"IHDR", struct.pack(">2I5B", WIDTH, HEIGHT, 8, 2, 0, 0, 0))
            + chunk(b"IDAT", zlib.compress(raw, 9))
            + chunk(b"IEND", b""))

def render() -> bytes:
    buf = bytearray(WIDTH * HEIGHT * 3)
    for y in range(HEIGHT):
        shade = 5 + int(5 * abs(y - HEIGHT / 2) / (HEIGHT / 2))
        row = bytes((shade, shade, shade))
        start = y * WIDTH * 3
        buf[start:start + WIDTH * 3] = row * WIDTH

    cx, cy = WIDTH // 2, HEIGHT // 2
    circle(buf, cx, cy, 390, (27, 27, 27), 3)
    circle(buf, cx, cy, 365, (14, 14, 14), 2)
    circle(buf, cx, cy, 335, (20, 20, 20), 1)
    arc(buf, cx, cy, 390, -math.pi * 0.82, math.pi * 1.34, (118, 118, 118), 5)
    arc(buf, cx, cy, 365, math.pi * 0.12, math.pi * 0.56, (72, 72, 72), 3)
    draw_text(buf, "KLAY", cy - 65, 20, (248, 248, 248), 24)
    draw_text(buf, "OS", cy + 120, 10, (160, 160, 160), 22)
    return encode_png(buf)

def main() -> None:
    parser = argparse.ArgumentParser()
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_bytes(render())
    print(f"Generated {WIDTH}x{HEIGHT} KLAY wallpaper: {args.output}")

if __name__ == "__main__":
    main()
