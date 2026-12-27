"""See a picture the way colorblind players do: python tools/see_colorblind.py picture.png [out.png]
Writes one picture with four views: normal, two kinds of red-green, blue-yellow.
Full-strength simulation, Machado, Oliveira and Fernandes 2009. Most people are milder than this."""
import sys

import numpy as np
from PIL import Image

KINDS = [
    ("red-green (deutan)", [[0.367322, 0.860646, -0.227968], [0.280085, 0.672501, 0.047413], [-0.011820, 0.042940, 0.968881]]),
    ("red-green (protan)", [[0.152286, 1.052583, -0.204868], [0.114503, 0.786281, 0.099216], [-0.003882, -0.048116, 1.051998]]),
    ("blue-yellow (tritan)", [[1.255528, -0.076749, -0.178779], [-0.078411, 0.930809, 0.147602], [0.004733, 0.691367, 0.303900]]),
]


def see(im, matrix):
    a = np.asarray(im.convert("RGB"), np.float32) / 255
    a = np.where(a <= 0.04045, a / 12.92, ((a + 0.055) / 1.055) ** 2.4)
    a = np.clip(a @ np.array(matrix, np.float32).T, 0, 1)
    a = np.where(a <= 0.0031308, a * 12.92, 1.055 * a ** (1 / 2.4) - 0.055)
    return Image.fromarray((a * 255 + 0.5).astype(np.uint8))


if __name__ == "__main__":
    im = Image.open(sys.argv[1]).convert("RGBA")
    ground = Image.new("RGBA", im.size, (98, 122, 62, 255))   # see-through art is judged on grass
    ground.alpha_composite(im)
    views = [ground.convert("RGB")] + [see(ground, m) for _, m in KINDS]
    w, h = im.size
    out = Image.new("RGB", (w * 2, h * 2))
    for i, v in enumerate(views):
        out.paste(v, (i % 2 * w, i // 2 * h))
    path = sys.argv[2] if len(sys.argv) > 2 else "colorblind.png"
    out.save(path)
    print("top: normal, %s   bottom: %s, %s   -> %s" % (*[k for k, _ in KINDS], path))
