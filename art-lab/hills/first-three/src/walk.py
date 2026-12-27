"""Builds the walkable page of the first three hills. Run from the game folder, after tests/hill_ground.gd: walk.py <pictures> <page>"""
import base64, io, json, re, sys
from PIL import Image, ImageDraw
S, O = sys.argv[1] + '/', sys.argv[2] + '/'
sys.path.insert(0, 'tools')
K = 3.984802
txt = open('scripts/hills_data.gd').read()
H = {}
for nm, body in re.findall(r'\t"(\w+)": \{"kind"(.*?)"light"', txt, re.S):
    at = re.search(r'"at": Vector2\(([-\d.]+), ([-\d.]+)\)', body)
    f = lambda key: [[tuple(map(float, q)) for q in re.findall(r'Vector2\(([-\d.]+), ([-\d.]+)\)', l)]
                     for l in re.search(r'"%s": \[(.*?)\]\s*,\s*"' % key, body, re.S).group(1).split('PackedVector2Array') if 'Vector2(' in l]
    H[nm] = dict(at=(float(at[1]) * K, float(at[2]) * K), blocked=f('blocked'), slow=f('slow'), top=f('top'))
I = json.load(open(S + 'info.json')); D = {}
for n, p in I.items():
    g = Image.open(S + n + '_ground.png').convert('RGBA'); g.alpha_composite(Image.open(S + n + '_low.png').convert('RGBA'))
    g.convert('RGB').save(O + n + '.webp', lossless=True, method=2)
    Image.open(S + n + '_roof.png').convert('RGBA').save(O + n + '_roof.webp', lossless=True, method=2)
    m = [Image.new('L', g.size) for _ in range(3)]
    for h in H.values():
        for i, key in enumerate(('blocked', 'slow', 'top')):
            for poly in h[key]:
                q = [((x + h['at'][0] - p['at'][0]) / 2, (y + h['at'][1] - p['at'][1]) / 2) for x, y in poly]
                ImageDraw.Draw(m[i]).polygon(q, fill=255)
    b = io.BytesIO(); Image.merge('RGB', m).save(b, 'PNG', optimize=True)   # inside the data file, so the page may read its pixels
    # all trees of a place on one sheet, in rows
    ims = [Image.open(S + t[0]).convert('RGBA') for t in p['trees']]; x = y = hi = 0; pos = []
    sheet = Image.new('RGBA', (1400, 6000))
    for im in ims:
        if x + im.width > 1400: x, y, hi = 0, y + hi, 0
        sheet.paste(im, (x, y)); pos.append((x, y)); x += im.width; hi = max(hi, im.height)
    sheet.crop((0, 0, 1400, max(1, y + hi))).save(O + n + '_trees.webp', lossless=True, method=2)
    D[n] = dict(walk='data:image/png;base64,' + base64.b64encode(b.getvalue()).decode(), w=g.width, h=g.height, trees=[[a, b, im.width, im.height, round(t[1]), round(t[2]), round(t[3]), round(t[4]), t[5]] for (a, b), im, t in zip(pos, ims, p['trees'])])
me = re.search(r'"?me"?:\s*"(data:[^"]+|[^"]+)"', open(O + '../../../flora/gold-plains-opus/page/walk-data.js').read())
D['me'] = me[1]
open(O + 'walk-data.js', 'w').write('const WALK=' + json.dumps(D, separators=(',', ':')) + ';')
print({n: (v['w'], v['h'], len(v['trees'])) for n, v in D.items() if n != 'me'}, me[1][:40])
