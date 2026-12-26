import base64, io, json, os
from PIL import Image
D = "D:/Monkey Island/art-lab/8-big-places/"
R = "D:/Monkey Island/art-lab/_reference/"

def uri(img):
    b = io.BytesIO(); img.save(b, "PNG", optimize=True)
    return "data:image/png;base64," + base64.b64encode(b.getvalue()).decode()

def ground(name, box):
    c = Image.open(R + name).convert("RGB").crop(box); w, h = c.size
    t = Image.new("RGB", (w * 2, h * 2))
    t.paste(c, (0, 0)); t.paste(c.transpose(0), (w, 0)); t.paste(c.transpose(1), (0, h)); t.paste(c.transpose(3), (w, h))
    return t

grounds = {
    "grass": ground("game-meadow-top-half.png", (530, 180, 620, 290)),
    "sand": ground("game-beach.png", (100, 610, 230, 690)),
    "sea": ground("liked-sea-right-half.png", (1208, 520, 1280, 576)),
}

mp = Image.open(R + "island-map.png").convert("RGB")
crops = {"ship": (130, 325, 225, 390), "fall": (520, 340, 650, 430), "volcano": (750, 378, 915, 492),
         "cliffs": (260, 285, 480, 400), "mouth": (1020, 470, 1150, 590), "keys": (690, 80, 1180, 360),
         "mangrove": (720, 700, 925, 790)}

def pic(name, scale=2):
    im = Image.open(D + name + ".png").convert("RGBA")
    return {"u": uri(im), "w": im.width * scale, "h": im.height * scale}

def fall(n):
    im = Image.open(D + "fall_%d_strip.png" % n).convert("RGBA")
    return {"u": uri(im), "w": 400, "h": 480, "anim": 1}

F = "first: %s Closer: %s"
# key, title, note about "Now", favourite, why, ground, pictures, [(difference, seen first, found closer)], use ideas
S = [
("ship", "1. Sunken pirate ship (outside and one room)", "A small icon on the map.", 5, "You read it as a ship from far off, and the whole inside is open to walk.", "sea",
 lambda n: [pic("ship_%d" % n), dict(pic("shiproom_%d" % n), nog=1)], [
 ("Lying on its side, masts in the water.", "a tipped deck facing you.", "the captain's cabin with its map and chest."),
 ("Broken in two, stern high on rocks.", "two halves with sea between.", "a flooded hold full of cargo."),
 ("Upright, sunk to the deck.", "masts and castle standing out of the sea, a gull.", "hammocks and a table still laid."),
 ("Wedged between two cliffs.", "a ship hanging in the air, cargo on a rope.", "the gun deck, ports open."),
 ("Only the ribs and keel are left.", "a huge skeleton of a ship.", "a treasure room."),
 ("Taken over by mangrove and coral, lamps still lit.", "warm windows in a wreck.", "a cabin grown through with roots.")]),
("fall", "2. Waterfall (animated)", "None. The map marks one where the river leaves the Northern Ridge.", 5, "The arch gives it a shape nothing else on the island has.", "grass",
 lambda n: [fall(n)], [
 ("One tall narrow fall.", "a white line down a dark cleft.", "deep shadow behind the water."),
 ("A wide curtain.", "a wall of water.", "a dark gap at its right side."),
 ("Three steps with small pools.", "a staircase of water.", "pools you could drink from."),
 ("Split by a pale tooth of rock.", "two streams and a white rock.", "the tooth as a climbing target."),
 ("Through a natural stone arch.", "the arch.", "the water falling behind it."),
 ("Low and roaring, mossy ledges.", "spray and green.", "wide ledges to stand on.")]),
("cave", "3. Cave behind the waterfall", "Does not exist.", 3, "The wall painting is a clue players will want to solve together.", None,
 lambda n: [pic("cave_%d" % n)], [
 ("Glowing mushrooms round a black pool.", "blue light.", "something could be under the water."),
 ("An old hideout.", "a campfire and a bed.", "tally marks counting someone's days."),
 ("A painted map on the wall.", "torches and hand prints.", "one place scratched out."),
 ("Crystals in a cracked wall.", "glints in the dark.", "crystals to break off."),
 ("A burial with small boats.", "candles on a ledge.", "skulls and offerings."),
 ("A long passage with daylight at the end.", "light far away.", "a second way out.")]),
("volcano", "4. Volcano", "An orange patch on the map.", 3, "A green crater with a hot lake is a surprise and gives players a reason to climb.", "grass",
 lambda n: [pic("volcano_%d" % n)], [
 ("The classic cone with a red mouth.", "smoke and glow.", "lava lines and dead trees."),
 ("One side broken open.", "a split mountain.", "an old lava path to walk up."),
 ("Sleeping, green, with a hot lake.", "white steam.", "warm water in the crater."),
 ("Behind an ash plain with steaming vents.", "grey ground.", "vents that could cook food."),
 ("Black glass shards. A weaker one, the shards look stiff.", "blue-black spikes.", "sharp glass for tools."),
 ("A ring of dark needles round a small mouth.", "the needles.", "the burning pit inside them.")]),
("cliffs", "5. Mountains and cliffs (wall, corner, ledge, one path up)", "Grey areas with a line on the map.", 2, "The fluted grey rock with green tops reads clearly as a place you cannot cross.", "grass",
 lambda n: [pic("cliffs_%d" % n)], [
 ("Layered brown with ledges.", "the bands.", "ledges to stand on."),
 ("Grey fluted rock with green tops.", "tall columns of stone.", "the one stair up."),
 ("Black basalt columns.", "a dark organ-pipe wall.", "the column tops as steps."),
 ("Pale limestone with holes.", "a white face with hanging plants.", "holes worth looking into."),
 ("Red-brown crags.", "hard shadows.", "tight corners to hide in."),
 ("Mossy rainforest wall with streams.", "green.", "small streams to drink from.")]),
("mouth", "6. Cave mouth and mountain cave", "A dark arch at Windward Steps on the map.", 4, "A skull in the rock is seen from across the island and begs to be entered.", "grass",
 lambda n: [pic("mouth_%d" % n), dict(pic("inside_%d" % n), nog=1)], [
 ("A low crack behind hanging roots.", "roots over a shadow.", "a tight winding passage with bats."),
 ("A wide sea cave.", "water in the doorway.", "a pool lit from below."),
 ("An old mine entrance.", "beams, rails and a lamp.", "carts and gold flecks."),
 ("A rock like a skull.", "the face.", "a great beast's bones and claw marks."),
 ("A hole in the ground with a rope.", "a ladder going down.", "a round room under one ray of light."),
 ("A lava tube. A weaker one, the mouth looks like a tyre.", "rings and red cracks.", "a smooth tunnel with red veins.")]),
("keys", "7. Whistling Keys", "Small islands with geysers on the map.", 5, "The arches and sand bars make a route you can plan and cross.", "sea",
 lambda n: [pic("keys_%d" % n)], [
 ("Flute-shaped chimneys.", "tall pipes of rock.", "the holes that whistle."),
 ("Low black shelves with blow holes.", "jets of water.", "flat rock to cross between jets."),
 ("Tall needles with nests.", "needles.", "eggs up high."),
 ("Pale mineral terraces.", "white steps.", "warm shallow basins."),
 ("Arches joined by sand bars.", "the arches.", "paths at low tide."),
 ("Green tops, cut under at the base.", "floating gardens.", "shade and shelter beneath.")]),
("springs", "8. Hot springs", "Does not exist.", 1, "Pale basins look clearly like a place to rest. The steam is the weak part in all six.", "grass",
 lambda n: [pic("springs_%d" % n)], [
 ("Stepped pale basins.", "white terraces.", "three pools of different heat."),
 ("One deep blue eye with an orange rim.", "the colour.", "water too hot to enter."),
 ("Bubbling mud.", "brown bubbles.", "mud to smear on."),
 ("A steaming stream through ferns.", "green and steam.", "a long soak."),
 ("Black rock with red cracks.", "the red.", "heat for cooking."),
 ("An old built bath. Plainer than the rest.", "cut stone.", "who built it.")]),
("mangrove", "9. Mangrove and reef edge", "A red reef patch on the map.", 1, "High roots over narrow channels change how you move, which no other place does.", "sea",
 lambda n: [pic("mangrove_%d" % n)], [
 ("High arching roots, narrow channels.", "a tangle.", "paths only a swimmer fits."),
 ("Dead grey trees in clear water.", "bare white shapes.", "fish you can see."),
 ("Coral gardens.", "colour under water.", "reef to dive on."),
 ("Mud flats at low tide. A weaker one, the mud swirls.", "brown flats.", "crabs and shells."),
 ("A small boat sunk in the roots.", "the hull.", "what was left aboard."),
 ("Giant shells and sea fans. A weaker one, the clams look flat.", "huge shells.", "pearls, at a risk.")]),
("secret", "10. The place nobody expects", "Nothing like these exists.", 4, "A giant crowned head under a crater lake is the one that makes people call their friends over.", "mixed",
 lambda n: [pic("secret_%d" % n)], [
 ("A lighthouse whose lamp is still warm.", "a light at night.", "someone was just here. <br><b>Use:</b> relight it to guide boats or call a rescue."),
 ("An empty rope village in giant trees.", "bridges overhead.", "homes left in a hurry. <br><b>Use:</b> a safe base above animals, with bridges to repair."),
 ("A temple roof that shows at low tide.", "a lit window at sea.", "columns going down. <br><b>Use:</b> a timed dive, leave before the tide returns."),
 ("A crater lake with a huge statue under it.", "a crown and a hand.", "the face below. <br><b>Use:</b> drain or dive the lake to open it."),
 ("A second, much older plane in the cliffs.", "a red tail.", "an earlier survivor's bones. <br><b>Use:</b> parts and a diary that warn what comes next."),
 ("A sealed metal door in the mountain.", "a red light.", "it still has power. <br><b>Use:</b> a late goal needing several players and a fuse.")]),
]

import random
from collections import Counter
random.seed(3)
cols=[c for c,n in Counter(grounds["sea"].get_flattened_data()).most_common(3)]
sea=Image.new("RGB",(256,256),cols[0])
for k in range(260):
    x,y,c=random.randrange(250),random.randrange(256),cols[1 if k%3 else 2]
    for i in range(random.choice((4,6,8))): sea.putpixel(((x+i)%256,y//2*2),c); sea.putpixel(((x+i)%256,y//2*2+1),c)
grounds["sea"]=sea
data = {"g": {k: {"u": uri(v), "w": v.width, "h": v.height} for k, v in grounds.items()}, "s": []}
mixed = ["sea", "grass", "sea", "grass", "grass", "grass"]
for key, title, now, fav, why, g, pics, opts in S:
    sec = {"t": title, "now": now, "fav": fav, "why": why, "o": []}
    if key in crops:
        c = mp.crop(crops[key]); sec["nowimg"] = {"u": uri(c), "w": c.width * 2, "h": c.height * 2}
    for i, (diff, first, close) in enumerate(opts):
        sec["o"].append({"d": diff, "f": first, "c": close, "g": mixed[i] if g == "mixed" else g, "p": pics(i + 1)})
    data["s"].append(sec)

page = """<!DOCTYPE html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Beyond the Reef: the big places</title>
<meta name="claude:search" content="A picture gallery of pixel art design options for large places in an island survival game, such as a wreck, waterfalls, caves, a volcano and cliffs. The viewer compares six numbered designs per place on a dark page and answers with numbers.">
<style>
body{margin:0;padding:16px;background:#141517;color:#e6e2d8;font:15px/1.45 system-ui,sans-serif}
h1{font-size:22px}h2{margin:40px 0 8px;border-top:1px solid #34363a;padding-top:20px;font-size:19px}
nav a{color:#8bc3b0;margin-right:12px;display:inline-block}
.o{margin:22px 0;padding:12px;background:#1c1e21;border-radius:8px}
.n{font-size:34px;font-weight:800;margin-right:10px;color:#ffd56c}
.fav{background:#ffd56c;color:#141517;border-radius:4px;padding:1px 8px;font-weight:700;font-size:13px}
.row{display:flex;flex-wrap:wrap;gap:10px;margin:8px 0;align-items:flex-start}
.box{max-width:100%;overflow:auto;border-radius:4px}
.ground{padding:12px;width:max-content;image-rendering:pixelated;background-color:#121014}
.spr{image-rendering:pixelated;background-repeat:no-repeat}
.lab{font-size:12px;color:#9a978f;margin:6px 0 2px}
details summary{cursor:pointer;color:#8bc3b0}
@keyframes water{to{background-position-x:var(--end)}}
</style></head><body>
<h1>Beyond the Reef: the big places</h1>
<p>Ten places, six designs each. Nothing here is in the game. Answer with a name and a number, like <b>ship 3, falls 5</b>. Mixes are welcome ("ship 1 with the room of 6"). Each shows game size first; open <i>3x</i> to look closer. Swipe sideways on wide pictures.</p>
<nav id="nav"></nav><div id="page"></div>
<script>
const D=__DATA__;
const names=["ship","falls","hideout","volcano","cliffs","cave","keys","springs","mangrove","secret"];
const css=document.createElement("style");
css.textContent=Object.entries(D.g).map(([k,v])=>`.g-${k}{background-image:url(${v.u})}`).join("");
document.head.appendChild(css);
function el(t,c,h){const e=document.createElement(t);if(c)e.className=c;if(h!=null)e.innerHTML=h;return e}
function pics(o,s){const r=el("div","row");for(const p of o.p){const b=el("div","box"),g=el("div","ground"+(o.g&&!p.nog?" g-"+o.g:"")),i=el("div","spr");
 if(o.g&&!p.nog){const t=D.g[o.g];g.style.backgroundSize=`${t.w*s}px ${t.h*s}px`}
 i.style.width=p.w*s+"px";i.style.height=p.h*s+"px";i.style.backgroundImage=`url(${p.u})`;
 i.style.backgroundSize=`${p.w*s*(p.anim?4:1)}px ${p.h*s}px`;
 if(p.anim){i.style.setProperty("--end",-p.w*s*4+"px");i.style.animation="water .48s steps(4) infinite"}
 g.appendChild(i);b.appendChild(g);r.appendChild(b)}return r}
const page=document.getElementById("page"),nav=document.getElementById("nav");
D.s.forEach((s,k)=>{const a=el("a",null,(k+1)+" "+names[k]);a.href="#p"+k;nav.appendChild(a);
 const h=el("h2",null,s.t+` <small style="color:#8bc3b0">answer: “${names[k]}”</small>`);h.id="p"+k;page.appendChild(h);
 const n=el("div","o",`<b>Now</b>: ${s.now}`);
 if(s.nowimg){const i=el("img");i.src=s.nowimg.u;i.width=s.nowimg.w;i.style.cssText="display:block;max-width:100%;margin-top:8px";n.appendChild(i)}
 page.appendChild(n);
 s.o.forEach((o,j)=>{const d=el("div","o",`<span class="n">${j+1}</span>${s.fav==j+1?`<span class="fav">my pick</span> ${s.why}<br>`:""}${o.d}<br><span style="color:#c9c0a6">You see first ${o.f} Closer: ${o.c}</span>`);
  d.appendChild(el("div","lab","game size"));d.appendChild(pics(o,1));
  const x=el("details",null,"<summary>3x closer</summary>");x.addEventListener("toggle",()=>{if(x.open&&x.children.length<2)x.appendChild(pics(o,3))});d.appendChild(x);page.appendChild(d)})});
</script></body></html>"""
open(D + "index.html", "w", encoding="utf-8").write(page.replace("__DATA__", json.dumps(data)))
print(os.path.getsize(D + "index.html"))
