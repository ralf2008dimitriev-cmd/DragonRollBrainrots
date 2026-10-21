#!/usr/bin/env python3
"""Write assets/textures/stud.png: one classic Roblox stud as a 64x64 tile (white = light, black = shadow, alpha =
strength) that tints over any part colour. Plain zlib PNG writer, no image library needed."""
import math, pathlib, struct, zlib

N = 64
rows = []
for y in range(N):
    row = bytearray([0])  # filter: none
    for x in range(N):
        dx, dy = (x + 0.5 - N / 2) / (N / 2), (y + 0.5 - N / 2) / (N / 2)
        r = math.hypot(dx, dy)
        light, alpha = 0, 0
        if r < 0.62:  # the stud's top: lit toward the top-left
            light, alpha = 255, int(70 * max(0.0, (-dx - dy) / 1.2 + 0.25))
        elif r < 0.72:  # its rim: bright on the top-left, shadow on the bottom-right
            t = (-dx - dy) / (math.hypot(dx, dy) * 1.414)
            light, alpha = (255, int(140 * t)) if t > 0 else (0, int(-150 * t))
        elif r < 0.86:  # shadow cast to the bottom-right
            t = (dx + dy) / (math.hypot(dx, dy) * 1.414)
            light, alpha = 0, int(max(0.0, t) * 90 * (0.86 - r) / 0.14)
        row += bytes([light, light, light, max(0, min(255, alpha))])
    rows.append(bytes(row))

def chunk(kind, data):
    return struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data) & 0xFFFFFFFF)

png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", N, N, 8, 6, 0, 0, 0)) \
    + chunk(b"IDAT", zlib.compress(b"".join(rows), 9)) + chunk(b"IEND", b"")
out = pathlib.Path(__file__).resolve().parent.parent / "assets/textures/stud.png"
out.write_bytes(png)
print(out, len(png), "bytes")
