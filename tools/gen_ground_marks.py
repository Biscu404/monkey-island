"""Draws art/map/ground_marks.png (512 x 512, repeats): R small tufts of grass, G small chips of stone (0 a stage less,
128 nothing, 255 a stage more), one pixel per art pixel; B the loose patches, 10 x 10 cells of 430 world units over the
whole picture (1 - distance / radius, 128 = 0). Only needed when the shapes should change."""
import sys

import numpy as np
from PIL import Image

N = 512
rng = np.random.default_rng(11)
out = np.full((N, N, 3), 128, np.uint8)


def put(y, x, channel, up):
    out[int(y) % N, int(x) % N, channel] = 255 if up else 0


for channel in (0, 1):
    for cy in range(46):
        for cx in range(34):
            h = rng.random()
            if h < 0.66:
                continue
            x, y = int((cx + rng.random() * 0.8) * N / 34), int((cy + rng.random() * 0.8) * N / 46)
            up = h > 0.83
            if channel == 0:
                for dx in range(-3, 4):
                    if dx % 2 == 1:
                        for dy in range(2 + int(rng.random() * 4)):
                            put(y - dy, x + dx, 0, up)
                    elif abs(dx) <= 2:
                        put(y, x + dx, 0, up)
            else:
                r = 1.5 + 2.5 * rng.random()
                for dy in range(-5, 5):
                    for dx in range(-7, 8):
                        if abs(dx) * 0.7 + abs(dy + 1) * 1.3 + 0.4 * rng.random() * dx < r:
                            put(y + dy, x + dx, 1, up)

yy, xx = np.mgrid[0:N, 0:N] * (4300.0 / N)
patch = np.full((N, N), -1.0)
for cy in range(10):
    for cx in range(10):
        if rng.random() > 0.34:
            continue
        x, y, r = (cx + rng.random()) * 430, (cy + rng.random()) * 430, 34 + 55 * rng.random()
        dx = (xx - x + 2150) % 4300 - 2150
        dy = (yy - y + 2150) % 4300 - 2150
        patch = np.maximum(patch, 1 - np.hypot(dx, dy * 1.35) / r)
out[..., 2] = np.clip(128 + patch * 127, 0, 255).round()
Image.fromarray(out).save(sys.argv[1])
