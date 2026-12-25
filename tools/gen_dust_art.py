#!/usr/bin/env python3
"""Draws art/fx/dust.png: a sprint dust puff, three 6x6 frames. Overwrites the file."""
import os, struct, zlib

FRAMES = [
    ["......", "......", "..ab..", ".abbb.", ".bbbb.", "......"],
    ["......", ".ab...", "abbb..", ".bb.ab", "....bb", "......"],
    ["a.....", "....b.", "..b...", "......", ".b...a", "......"],
]
COLOURS = {"a": (196, 176, 140, 210), "b": (160, 142, 112, 180), ".": (0, 0, 0, 0)}

raw = b"".join(b"\x00" + b"".join(bytes(COLOURS[c]) for f in FRAMES for c in f[y]) for y in range(6))
chunk = lambda kind, data: struct.pack(">I", len(data)) + kind + data + struct.pack(">I", zlib.crc32(kind + data))
png = b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", 18, 6, 8, 6, 0, 0, 0)) + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b"")
os.makedirs("art/fx", exist_ok=True)
open("art/fx/dust.png", "wb").write(png)
