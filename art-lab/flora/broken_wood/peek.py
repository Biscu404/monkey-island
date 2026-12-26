"""Quick look: every option on ground and ash, colour, grey and flat silhouette."""
import os, sys
from PIL import Image, ImageDraw
H = os.path.dirname(os.path.abspath(__file__))
names = ['fireweed', 'ash_fern', 'stump_shoots', 'shelf_fungus']
rows = [[f'{n}_{l}' for l in 'abc'] for n in names] + [['fireweed_2', 'fireweed_3', 'ash_fern_2', 'stump_shoots_2', 'shelf_fungus_2', 'wild_seat']]
W, R = 180, 22
S = Image.new('RGBA', (W * 4, R * len(rows)), (0x7a, 0x7c, 0x56, 255))
d = ImageDraw.Draw(S)
for c, bg in enumerate([(0x7a, 0x7c, 0x56), (0x70, 0x70, 0x78), (0x4a, 0x32, 0x28), (0x7a, 0x7c, 0x56)]):
    d.rectangle((c * W, 0, c * W + W - 1, S.height), fill=bg)
    for y, r in enumerate(rows):
        x = c * W + 4
        for n in r:
            im = Image.open(os.path.join(H, n + '.png')).convert('RGBA')
            if c == 3:
                m = im.getchannel('A').point(lambda v: 255 if v == 255 else 0)
                im = Image.new('RGBA', im.size, (20, 20, 20, 255)); im.putalpha(m)
            S.alpha_composite(im, (x, y * R + R - 2 - im.height)); x += im.width + (6 if y == 4 else 22)
S = S.resize((S.width * 6 // 1, S.height * 6), 0)
S.save(sys.argv[1])
S.convert('L').save(sys.argv[1].replace('.png', '_grey.png'))
