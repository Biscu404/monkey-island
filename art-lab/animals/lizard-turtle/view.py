"""python -I view.py sheet.png fw fh scale out.png  -- enlarged contact sheet with cell lines, on a mid ground"""
import sys
from PIL import Image, ImageDraw

src, fw, fh, k, out = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4]), sys.argv[5]
im = Image.open(src).convert("RGBA")
bg = Image.new("RGBA", im.size, (150, 170, 110, 255))
bg.alpha_composite(im)
bg = bg.resize((im.width * k, im.height * k), Image.NEAREST)
d = ImageDraw.Draw(bg)
for x in range(0, im.width + 1, fw):
    d.line([(x * k, 0), (x * k, bg.height)], fill=(90, 100, 70, 255))
for y in range(0, im.height + 1, fh):
    d.line([(0, y * k), (bg.width, y * k)], fill=(90, 100, 70, 255))
bg.save(out)
