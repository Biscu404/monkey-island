"""Finishes art/map/ground_ids.png, the picture the ground shader reads: water takes the nearest land's ground, and
the blue channel holds the light softened over the 5 x 5 pixels around. Also writes art/map/ground_around.png.
Input: the raw picture written by tools/dump_ground_ids.gd (R 255 = water). Run after any change to the areas."""
import sys
from collections import deque

import numpy as np
from PIL import Image


RANK = [0, 5, 9, 6, 8, 10, 7, 8.5, 3, 1, 0.5, 2, 4]   # the same list as in ground.gdshader


def finish(t):
    h, w, _ = t.shape
    q = deque((y, x) for y in range(h) for x in range(w) if t[y, x, 0] != 255)
    while q:
        y, x = q.popleft()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            a, b = y + dy, x + dx
            if 0 <= a < h and 0 <= b < w and t[a, b, 0] == 255:
                t[a, b] = t[y, x]
                q.append((a, b))
    p = np.pad(t[..., 1].astype(float), 2, "edge")
    total = weight = 0.0
    for dy in range(-2, 3):
        for dx in range(-2, 3):
            g = max(np.exp(-0.55 * (dx * dx + dy * dy)) - 0.033, 0.0)
            total = total + g * p[2 + dy:2 + dy + h, 2 + dx:2 + dx + w]
            weight += g
    t[..., 2] = np.round(total / weight)
    return t


def around(t):
    """Up to four grounds within the 5 x 5 pixels around each one, lowest first, 255 = none (ground_around.png)."""
    h, w, _ = t.shape
    p = np.pad(t[..., 0], 2, "edge")
    out = np.full((h, w, 4), 255, np.uint8)
    for y in range(h):
        for x in range(w):
            near, count = np.unique(p[y:y + 5, x:x + 5], return_counts=True)
            near = near[np.argsort(-count, kind="stable")][:4]
            near = sorted(near, key=lambda g: RANK[g])
            out[y, x, :len(near)] = near
    return out


if __name__ == "__main__":
    out = finish(np.array(Image.open(sys.argv[1]).convert("RGB")).copy())
    Image.fromarray(out).save(sys.argv[2])
    Image.fromarray(around(out), "RGBA").save(sys.argv[3])
    print("share with only one ground near: %.2f" % (around(out)[..., 1] == 255).mean())
