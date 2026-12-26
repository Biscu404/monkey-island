"""Builds gallery.html: every picture at art-pixel size, shown at game size and 3x by CSS."""
import base64, io, os
from PIL import Image, ImageDraw
import sheet

HERE = os.path.dirname(os.path.abspath(__file__))
ART = os.path.join(HERE, '..', '..', '.claude', 'worktrees', 'overnight', 'art')
BIG = sheet.SURV
SMALL = BIG.resize((round(BIG.width * 17 / BIG.height), 17), Image.NEAREST)

def scene(path, ground):
    spr = Image.open(path).convert('RGBA')
    spr = spr.crop(spr.getbbox())
    sv = sheet.SURV
    w, h = spr.width + sv.width + 20, max(spr.height, sv.height) + 16
    c = sheet.ground_(ground, w, h)
    x, foot = 8, h - 8
    sheet.shadow(c, x + spr.width // 2, foot - 6, int(spr.width * 0.4), 6)
    c.alpha_composite(spr, (x, foot - spr.height))
    sx = x + spr.width + 4
    sheet.shadow(c, sx + sv.width // 2, foot - 3, 8, 3)
    c.alpha_composite(sv, (sx, foot - sv.height - 2))
    return c

def pic(img, k, alt):
    b = io.BytesIO(); img.convert('RGB').save(b, 'PNG', optimize=True)
    src = 'data:image/png;base64,' + base64.b64encode(b.getvalue()).decode()
    return (f'<div class="pics" data-w="{img.width}" data-k="{k}"><figure><div class="scroll"><img src="{src}" width="{img.width*k}" height="{img.height*k}" alt="{alt}, game size"></div>'
            f'<figcaption>game size</figcaption></figure><figure><div class="scroll big"></div><figcaption>3x</figcaption></figure></div>')

A = []  # key, name, ground, now files, now note, favourite, why, six (difference, sees first, finds closer)
def add(key, name, ground, now, note, fav, why, *six): A.append((key, name, ground, now, note, fav, why, six))

add('camp', 'Old abandoned camp', 'grass', ['landmarks/old_camp.png'], 'The camp in the game today.', 6,
    'The boat ribs give it a shape you recognise from far away, and it looks like shelter.',
    ('Fallen tent and a chair facing the sea', 'a slumped pale tent', 'the cold fire and the chair somebody left looking out'),
    ('Lean-to with a tally post', 'a tilted plank roof', 'a post covered in hundreds of tally marks'),
    ('A raft that was never finished', 'stacked logs and a mast stump', 'loose lashings and timber still waiting. The weakest camp: it can read as a fence'),
    ('Camp dragged apart', 'a line of things leading to the trees', 'the line starts at the torn tent'),
    ('Neat camp gone to moss', 'a green-streaked tent', 'jars and seats still in their places'),
    ('Shelter in the ribs of a boat', 'a curved cage of ribs', 'a red blanket and a fire ring inside'))
add('pirate', 'Pirate camp ruins', 'grass', ['things/mark_ruin.png'], 'Today: one small marker, shared with the stone ruin.', 5,
    'One giant tree with a fort in its roots is a landmark nothing else on the island looks like.',
    ('Broken palisade ring with one tower', 'the tower and its flag cloth', 'gaps in the ring and a cold fire'),
    ('Stone walls and a hanging gate', 'a solid grey front', 'the gate on one hinge and a torn red banner'),
    ('Huts around a burnt mast', 'three thatch roofs and a black pole', 'the fire ring and crates between them'),
    ('Cannons pointing inland', 'three guns in a row', 'they face the island, not the sea'),
    ('Fort eaten by a giant tree', 'the huge crown', 'walls and a cannon caught in the roots'),
    ('Fort dug into a hillside', 'a green mound with a dark door', 'beams, a lantern and a cannon by the step'))
add('ruin', 'Stone ruin', 'grass', ['things/mark_ruin.png'], 'Today: the same small marker as the pirate camp.', 5,
    'A round sunken court with water in the middle makes you want to walk down into it.',
    ('Stairs ending in the air', 'a climbing diagonal', 'the last step leads nowhere'),
    ('A doorway with nothing behind', 'a standing frame', 'grass seen through the door'),
    ('Stepped platform with an altar', 'a low broad block', 'the altar stone on top. Weak: the steps run together'),
    ('Leaning pillars, two fallen', 'uneven uprights', 'the fallen drums in the grass'),
    ('Sunken round court', 'a ring of stones', 'a paved floor and a pool'),
    ('Half-buried face in a wall', 'a heavy wall', 'eyes, nose and mouth. The face is subtle, maybe too subtle'))
add('hull', 'Boat hull on the beach', 'sand', ['things/mark_hull.png'], 'The hull in the game today.', 2,
    'It turns a wreck into a place: you can see somebody living under it.',
    ('Ribs in the sand', 'a row of curved ribs', 'the keel and a loose plank'),
    ('Upside down, propped as a roof', 'a boat on legs', 'a bench and a cold fire underneath'),
    ('Bow sticking out of a dune', 'a sharp point rising', 'sand has swallowed the rest'),
    ('Split in half', 'two pieces apart', 'cargo spilled in the break'),
    ('Burnt', 'a black shape on pale sand', 'ash around the charred ribs'),
    ('Overgrown dugout canoe', 'a long pale sliver', 'plants growing inside it'))
add('crabs', 'Crab rocks', 'sand', ['things/mark_crabs.png'], 'The crab rocks in the game today.', 2,
    'The tide pool gives a reason to come back: something could be stranded in it.',
    ('Flat shelf of holes', 'a low dark slab', 'holes with crabs and a small pool'),
    ('Boulders round a tide pool', 'blue water inside rock', 'crabs on the rim'),
    ('Ridge like a spine', 'a row of points', 'gaps between the points'),
    ('Stacked slabs with dark gaps', 'flat layers', 'black slots something could hide in'),
    ('Pale coral rock', 'a white spiked mass', 'sharp ridges and shells'),
    ('Rock arch with seaweed', 'a hole you can see through', 'weed hanging and a pool below'))
add('tree', 'Lone tree', 'grass', ['landmarks/lone_tree.png'], 'The tree in the game today.', 4,
    'A hollow you can stand in is something to do, and it shows from a distance.',
    ('Leaning, wide flat crown', 'a slanted trunk', 'vines under the crown'),
    ('Split by lightning, half alive', 'a bare broken limb', 'the black split in the trunk'),
    ('Strangler fig', 'a curtain of hanging roots', 'the trunk is many stems'),
    ('Hollow trunk', 'a dark doorway', 'room inside to leave things'),
    ('Very old and wide', 'a blue-green crown', 'roots like low walls'),
    ('Bent by the wind like a wave', 'an arch', 'you can walk under it'))
add('lookout', 'Lookout', 'grass', [], 'Not in the game yet.', 1,
    'A trunk, a platform and a missing rung explain themselves: climb it, and repair it.',
    ('Rope ladder to a platform on a trunk', 'a canvas roof in the air', 'one rung is missing'),
    ('Leaning driftwood and plank tower', 'a crooked frame with a red flag', 'mismatched timber and a broken ladder'),
    ('Stone cairn with a fire basket', 'a tall pile of stone', 'the iron basket and spare wood'),
    ("A ship's crow's nest on land", 'a tub on a mast with ropes', 'the ladder and the stakes holding the ropes'),
    ('Platform on a rock needle', 'a deck on a grey spike', 'the knotted rope that is the only way up'),
    ('A fallen tower you can walk along', 'a long sloping frame', 'missing boards and spilled cargo'))
add('cross', 'Old crossings', 'grass', ['things/post.png'], 'Rivers today use plain planks and this post.', 1,
    'It is the clearest narrow path: two players meet on it and one has to give way.',
    ('Huge mossy log', 'a fat green-brown bar', 'pale footholds worn into it'),
    ('Rock steps with foam', 'a dotted line of stones', 'gaps you have to step across'),
    ('Two trunks fallen together', 'a long X', 'the torn-up root ball at one end'),
    ('Living roots grown across', 'a tangled web', 'a crooked root for a handrail'),
    ('Split log, middle under water', 'two halves dipping in', 'the broken middle you have to wade'),
    ('Boulder jam with driftwood', 'a grey mass', 'sticks caught on the upstream side'))
add('expedition', 'Things left by a lost expedition', 'grass', [], 'Not in the game yet.', 5,
    'The door bent outward asks a question no other option asks.',
    ('Weather station with a vane', 'the big red arrow', 'the louvred box hanging open and scattered pages'),
    ('Canvas laboratory', 'a torn pale tent', 'specimen jars, one broken'),
    ('Radio mast fallen across a hut', 'a long steel lattice', 'the radio on the ground that could still crackle'),
    ('Field camp with numbered posts', 'a tent and posts walking away', 'the map with one place crossed out'),
    ('Container, door bent from inside', 'a rusty green box', 'the door peeled outward and marks leading away'),
    ('Jeep swallowed by vines', 'wheels and a windscreen frame', 'the spare tyre and vines through the seats'))

out = ['''<title>Beyond the Reef: ruins and old places</title>
<meta name="claude:search" content="A gallery of pixel-art designs for old places on a survival game island: camps, ruins, wrecks, trees, lookouts and river crossings. Each has six numbered options at game size and at three times size, to choose from.">
<style>
body{background:#14151a;color:#d8d6d0;font:15px/1.45 system-ui,sans-serif;margin:0 auto;padding:16px;max-width:1100px}
h1{font-size:22px}h2{margin:40px 0 4px;border-top:1px solid #333;padding-top:20px}
p{margin:4px 0}.dim{color:#989690}
img{image-rendering:pixelated;display:block}
.scroll{overflow:auto;max-width:100%}
.pics{display:flex;flex-wrap:wrap;gap:12px;align-items:flex-start;margin:8px 0}
figure{margin:0;max-width:100%;min-width:0}figcaption{color:#77756f;font-size:12px}
.opt{margin:22px 0}.n{font-size:34px;font-weight:800;margin-right:10px;vertical-align:middle}
.fav{border-left:4px solid #e8c56a;padding-left:12px}.fav .why{color:#e8c56a}
nav a{color:#9cc8e8;margin-right:12px;white-space:nowrap}
</style>
<h1>Ruins and old places</h1>
<p>Nine places, six designs each. The survivor stands beside every picture. A star marks my favourite. Nothing goes into the game until you pick.</p>
<p>Answer with the place and number, such as <b>camp 3, lookout 1</b>. Mixes are welcome ("body of 2, roof of 6").</p>
<p class="dim">Each design was judged by eye on game ground. I shaded them straight from their 3D shapes, so there were no separate silhouette and three-tone passes.</p>''']
out.append('<nav>' + ''.join(f'<a href="#{a[0]}">{a[1]}</a>' for a in A) + '</nav>')
for key, name, ground, now, note, fav, why, six in A:
    sheet.SURV = SMALL if key == 'tree' else BIG
    k = 3 if key == 'tree' else 2
    out.append(f'<h2 id="{key}">{name}</h2><div class="opt"><p><b>Now</b> <span class="dim">{note}</span></p>')
    for f in now: out.append(pic(scene(os.path.join(ART, f), ground), k, name + ' now'))
    out.append('</div>')
    for i, (diff, first, close) in enumerate(six, 1):
        f = i == fav
        out.append(f'<div class="opt{" fav" if f else ""}"><p><span class="n">{i}{" &#9733;" if f else ""}</span><b>{diff}</b></p>'
                   f'<p class="dim">You see first: {first}. Closer: {close}.</p>' + (f'<p class="why">My favourite. {why}</p>' if f else '')
                   + pic(scene(os.path.join(HERE, f'{key}_{i}.png'), ground), k, f'{name} {i}') + '</div>')
out.append('''<script>
for(const p of document.querySelectorAll('.pics')){const s=p.querySelector('img'),b=s.cloneNode();b.width=s.width*3;b.height=s.height*3;b.alt=s.alt.replace('game size','3x');p.querySelector('.big').append(b)}
</script>''')
open(os.path.join(HERE, 'gallery.html'), 'w', encoding='utf-8').write('<!DOCTYPE html>\n<meta charset="utf-8">\n<meta name="viewport" content="width=device-width,initial-scale=1">\n' + '\n'.join(out))
print(os.path.getsize(os.path.join(HERE, 'gallery.html')))
