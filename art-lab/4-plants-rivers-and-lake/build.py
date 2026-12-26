import base64, io, json, random
from PIL import Image, ImageDraw
REF = 'D:/Monkey Island/art-lab/_reference/'
ART = 'D:/Monkey Island/.claude/worktrees/overnight/art/'
L = lambda p: Image.open(p).convert('RGBA')
big = lambda im, s: im.resize((im.width * s, im.height * s), 0)
meadow = L(REF + 'game-meadow-top-half.png').crop((0, 0, 1280, 719))
beachshot = L(REF + 'game-beach.png')

def cut(shot, box, tol):
    im = shot.crop(box); bg = im.getpixel((0, im.height // 2))
    im.putdata([(0, 0, 0, 0) if sum(abs(a - b) for a, b in zip(p[:3], bg[:3])) < tol else p for p in im.getdata()])
    return im
ann = cut(meadow, (622, 306, 661, 363), 24)
plane = big(L(REF + 'liked-plane-body.png'), 2)
ImageDraw.Draw(meadow).rectangle((616, 280, 668, 372), fill=meadow.getpixel((600, 330)))

def shadow(c, cx, y, w):
    s = Image.new('RGBA', c.size); d = ImageDraw.Draw(s)
    d.ellipse((cx - w // 2, y - w // 8, cx + w // 2, y + w // 8), fill=(20, 16, 24, 60)); c.alpha_composite(s)
def put(c, spr, cx, foot, s=3, shade=True):
    if shade: shadow(c, cx, foot - 5, int(spr.width * s * 0.65))
    c.alpha_composite(big(spr, s), (int(cx - spr.width * s / 2) // 3 * 3, int(foot - spr.height * s) // 3 * 3))
def survivor(c, cx, foot):
    shadow(c, cx, foot - 2, 36); c.alpha_composite(ann, (cx - 19, foot - 57))
def ground(w, h, kind):
    if kind == 'meadow': g = meadow.crop((150, 170, 150 + w, 170 + h)).copy()
    else:
        t = beachshot.crop((445, 385, 600, 450)); g = Image.new('RGBA', (w, h))
        for y in range(0, h, t.height):
            for x in range(0, w, t.width): g.paste(t, (x, y))
    return g
def clean(w, h):  # flat meadow with the screenshot's grass colour, for dense tests
    g = Image.new('RGBA', (w, h), meadow.getpixel((560, 340)))
    return g
def lake_bg(w, h, x0=700 - 330, y0=60):
    return big(L('lake_1.png'), 3).crop((x0, y0, x0 + w, y0 + h))

def comp(asset, files):
    ims = [L(f) for f in files]
    if asset == 'willow':
        c = meadow.crop((100, 180, 760, 680)).copy(); put(c, ims[0], 260, 480, 3, True); survivor(c, 560, 430)
    elif asset == 'reed':
        a, b = ims
        c = lake_bg(720, 420, 420, 30)
        rnd = random.Random(3)
        for k in range(12):
            y = 70 + k * 29; x = 280 + int(18 * __import__('math').sin(k * .8)) + rnd.randint(-22, 22)
            put(c, a if k % 3 else b, x, y + 40, 3, False)
        put(c, a, 500, 200); put(c, b, 620, 200); survivor(c, 560, 330)
    elif asset == 'lily':
        sheet = ims[0]; c = lake_bg(720, 330, 0, 90)
        c.alpha_composite(big(sheet, 3), (12, 6))
        rnd = random.Random(5)
        parts = [sheet.crop((0, 0, 30, 30)), sheet.crop((28, 6, 43, 28))]
        src = sheet.crop((0, 0, 44, 30))
        fl = sheet.crop((43, 6, 64, 30))
        for k, (x, y) in enumerate([(60, 160), (170, 190), (290, 150), (120, 230), (380, 220)]):
            c.alpha_composite(big(src, 3), (x, y)) if k < 3 else c.alpha_composite(big(src.transpose(0), 3), (x, y))
        c.alpha_composite(big(fl, 3), (200, 150)); c.alpha_composite(big(fl, 3), (400, 180))
        survivor(c, 660, 250)
    elif asset == 'float':
        sheet = ims[0]; c = lake_bg(720, 300, 120, 90)
        car, alg, ex = sheet.crop((0, 0, 50, 26)), sheet.crop((54, 0, 100, 26)), sheet.crop((102, 0, 132, 26))
        for im, x, y in [(alg, 40, 140), (alg, 260, 40), (car, 420, 150), (car, 470, 20), (car, 30, 30), (ex, 200, 180), (ex, 330, 110)]:
            c.alpha_composite(big(im, 3), (x, y))
        survivor(c, 670, 240)
    elif asset == 'bush':
        c = ground(600, 260, 'meadow'); put(c, ims[0], 130, 190); put(c, ims[0].transpose(0), 500, 230); survivor(c, 290, 200)
    elif asset == 'berry':
        c = ground(600, 260, 'meadow'); put(c, ims[0], 120, 190); put(c, ims[1], 450, 190); survivor(c, 285, 200)
    elif asset == 'ferns':
        c = ground(600, 260, 'meadow'); s = ims[0]
        put(c, s, 250, 170, 3, False); put(c, s.transpose(0), 340, 250, 3, False); survivor(c, 530, 170)
    elif asset == 'tallgrass':
        t, e = ims; c = clean(660, 330)
        rnd = random.Random(7)
        spots = [(110 + (k % 4) * 72 + (k // 4) * 30 + rnd.randint(-12, 12), 130 + (k // 4) * 55 + rnd.randint(-8, 8)) for k in range(12)]
        for k, (x, y) in enumerate(spots): put(c, t if k % 5 else t.transpose(0), x, y, 3, False)
        put(c, e, 75, 300, 3, False); put(c, e, 420, 305, 3, False)
        survivor(c, 240, 215)  # standing in front of the middle row
        put(c, t, 240, 245, 3, False); put(c, t, 560, 130, 3, False); survivor(c, 600, 260)
    elif asset == 'lowgrass':
        s = ims[0]; c = clean(660, 330); rnd = random.Random(9)
        parts = [s.crop((0, 0, 16, 16)), s.crop((16, 0, 32, 16)), s.crop((34, 0, 46, 16)), s.crop((48, 0, 60, 16)), s.crop((62, 0, 74, 16))]
        for k in range(60):
            p = parts[rnd.choice([0, 1, 0, 1, 0, 1, 2, 3, 4])]
            x = (k % 10) * 66 + rnd.randint(-10, 30); y = (k // 10) * 52 + rnd.randint(-6, 22)
            c.alpha_composite(big(p, 3), (max(0, x) // 3 * 3, max(0, y) // 3 * 3))
        survivor(c, 330, 200)
    elif asset == 'beach':
        c = ground(660, 200, 'sand'); s = ims[0]
        for p, x in enumerate((20, 170, 320)): c.alpha_composite(big(s.crop((p * 31, 0, p * 31 + 30, 20)), 3), (x + 15, 90 + 12 * p))
        survivor(c, 480, 150)
    if asset != 'willow':
        W = Image.new('RGBA', (c.width + plane.width + 12, c.height), c.getpixel((c.width - 1, 0)) if asset in ('tallgrass', 'lowgrass', 'bush', 'berry', 'ferns') else (102, 127, 62, 255))
        W.alpha_composite(c, (0, 0)); W.alpha_composite(plane, (c.width + 6, c.height // 2 - plane.height // 2)); c = W
    else:
        W = Image.new('RGBA', (c.width + plane.width + 12, c.height), (102, 127, 62, 255))
        W.alpha_composite(c, (0, 0)); W.alpha_composite(plane, (c.width + 6, 300)); c = W
    return c

D = {}
def uri(im):
    b = io.BytesIO(); im.save(b, 'PNG', optimize=True)
    return 'data:image/png;base64,' + base64.b64encode(b.getvalue()).decode()
def gif(frames, ms):
    b = io.BytesIO()
    f = [x.convert('RGB').quantize(128, dither=0) for x in frames]
    f[0].save(b, 'GIF', save_all=True, append_images=f[1:], duration=ms, loop=0, optimize=True)
    return 'data:image/gif;base64,' + base64.b64encode(b.getvalue()).decode()

A = json.load(open('notes.json', encoding='utf-8'))
def files(a, i):
    if a == 'reed': return [f'reed_{i}.png', f'cattail_{i}.png']
    if a == 'berry': return [f'berry_{i}.png', f'berry_{i}_empty.png']
    if a == 'tallgrass': return [f'tallgrass_{i}.png', f'tallgrass_{i}_edge.png']
    return [f'{a}_{i}.png']
NOW = {'willow': None, 'reed': None, 'lily': None, 'float': None, 'bush': ['plants/bush_large_1'],
       'berry': ['spots/berry_bush', 'spots/berry_bush_empty'], 'ferns': None, 'tallgrass': ['plants/tall_grass_1', 'plants/tall_grass_edge_1'],
       'lowgrass': None, 'beach': None}
def now_sheet(names, offs, size):
    s = Image.new('RGBA', size)
    for n, (x, y) in zip(names, offs):
        im = L(ART + n + '.png'); s.alpha_composite(im, (x, size[1] - im.height - y))
    return s
def now_comp(a):
    if a in ('bush', 'berry', 'tallgrass'):
        tmp = []
        for k, n in enumerate(NOW[a]):
            L(ART + n + '.png').save(f'_now{k}.png'); tmp.append(f'_now{k}.png')
        return comp(a, tmp)
    if a == 'ferns':
        now_sheet(['plants/fern_1', 'plants/big_leaf_1', 'plants/ground_leaf_1'], [(8, 2), (40, 2), (68, 2)], (80, 30)).save('_now0.png'); return comp(a, ['_now0.png'])
    if a == 'lowgrass':
        now_sheet(['plants/grass_low_1', 'plants/grass_low_2', 'plants/flowers_white', 'plants/flowers_yellow', 'plants/flowers_violet'],
                  [(1, 2), (17, 2), (34, 2), (48, 2), (62, 2)], (74, 16)).save('_now0.png'); return comp(a, ['_now0.png'])
    if a == 'beach':
        now_sheet(['plants/beach_shrub_1', 'plants/beach_vine_1', 'shore/seaweed_1'], [(4, 3), (31, 3), (60, 3)], (92, 20)).save('_now0.png'); return comp(a, ['_now0.png'])
    return None

html = []
for a in A:
    key, title = a['key'], a['title']
    html.append(f'<section id="{key}"><h2>{title}</h2><p class="fav">My pick: <b>{a["fav"][0]}</b>. {a["fav"][1]}</p>')
    water = key in ('lake', 'river')
    if water:
        now = L(REF + 'planned-lake.png').crop((0, 0, 1280, 720)).resize((960, 540), 0)
        D[key + 'n'] = uri(now.quantize(64))
    else:
        n = now_comp(key)
        if n: D[key + 'n'] = uri(n)
    if key + 'n' in D: html.append(f'<article><h3>Now</h3><div class="s"><img data-k="{key}n"></div></article>')
    else: html.append('<article><h3>Now</h3><p>Not in the game yet.</p></article>')
    for i in range(1, 7):
        k = f'{key}{i}'
        if water:
            frames = []
            for f in range(1, 4 if key == 'lake' else 5):
                c = big(L(f'{key}_{i}' + ('' if f == 1 else f'_f{f}') + '.png'), 3)
                if key == 'lake': survivor(c, 780, 300); c.alpha_composite(plane, (820, 40))
                else: survivor(c, 690, 90); c.alpha_composite(plane, (30, 450))
                frames.append(c)
            D[k] = gif(frames, 420 if key == 'lake' else 160)
            raw = L(f'{key}_{i}.png')
            z = raw.crop((180, 40, 300, 120)) if key == 'lake' else raw.crop((150, 40, 270, 140))
            D[k + 'z'] = uri(z); zw = z.width * 9; bg = 'transparent'
        else:
            fs = files(key, i)
            D[k] = uri(comp(key, fs))
            ims = [L(f) for f in fs]
            z = Image.new('RGBA', (sum(x.width + 4 for x in ims), max(x.height for x in ims) + 4))
            x = 2
            for im in ims: z.alpha_composite(im, (x, z.height - im.height - 2)); x += im.width + 4
            D[k + 'z'] = uri(z); zw = z.width * 9
            bg = {'beach': '#c7ae7c', 'lily': '#3d6e7a', 'float': '#3d6e7a'}.get(key, '#667f3e')
        weak = a.get('weak', {}).get(str(i))
        star = ' &#9733;' if i == a['fav'][0] else ''
        html.append(f'<article><h3><span>{i}</span>{a["lines"][i-1]}{star}</h3>' + (f'<p class="weak">Weak: {weak}</p>' if weak else '') +
                    f'<p class="l">Game size</p><div class="s"><img data-k="{k}"></div><p class="l">Three times</p><div class="s"><img data-k="{k}z" style="width:{zw}px;background:{bg}"></div></article>')
    html.append('</section>')

nav = ''.join(f'<a href="#{a["key"]}">{a["title"]}</a>' for a in A)
page = f'''<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Beyond the Reef: plants, rivers and the lake</title><style>
body{{margin:0;background:#171319;color:#f4eeda;font:16px/1.45 system-ui,sans-serif;padding:14px;max-width:1100px;margin:auto}}
h1{{font-size:24px}} h2{{margin:36px 0 4px;border-bottom:2px solid #453120;padding-bottom:6px}}
h3{{font-size:16px;font-weight:500;display:flex;gap:10px;align-items:baseline;margin:22px 0 6px}} h3 span{{font-size:40px;font-weight:800;color:#ffd56c;line-height:1}}
img{{image-rendering:pixelated;display:block;max-width:100%;height:auto}} .l{{font-size:12px;color:#a29c8c;margin:6px 0 2px}}
nav{{display:flex;flex-wrap:wrap;gap:6px}} nav a{{color:#f4eeda;background:#302628;padding:6px 10px;border-radius:6px;text-decoration:none}}
.fav{{color:#8bc3b0;margin:4px 0}} .weak{{color:#d26f50;margin:2px 0}}</style></head><body>
<h1>Plants, rivers and the lake</h1><p>Answer with a name and a number, such as "willow 2, bush 4". Mixes are welcome. Nothing is in the game yet. The plane at the side of each picture is the yardstick.</p>
<nav>{nav}</nav>{"".join(html)}
<script>const D={json.dumps(D)};for(const i of document.querySelectorAll('img[data-k]'))i.src=D[i.dataset.k]</script></body></html>'''
open('gallery.html', 'w', encoding='utf-8').write(page)
print(len(page) // 1024, 'KB')
