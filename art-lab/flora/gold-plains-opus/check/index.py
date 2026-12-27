import sys,re
s=open(r'D:\Monkey Island\art-lab\flora\boulder-fields-opus\page\index.html',encoding='utf8').read()
css=s[s.index('<style>'):s.index('</style>')]
css=css.replace('--bg:light-dark(#a9b392,#20241c);--ink:light-dark(#20261c,#e4e8d6);--stone:#3d4336;--foam:#f3f5e8','--bg:light-dark(#d9cc8d,#25210f);--ink:light-dark(#2a2412,#ece5cb);--stone:#4a3d22;--foam:#fbf5e0').replace('#b9c49c','#e0cc85').replace('#20261c;cursor','#2a2412;cursor').replace('#cdd6b2','#efe0a6')
css+='''h2.sm{font:700 18px Grandstander,sans-serif;margin:16px 0 8px}.amount{align-self:center;padding:0 6px}.bar{display:flex;flex-wrap:wrap;gap:8px}
'''
D=[
('red','Red grass','A few low tufts here and there, alone or in small groups. You can hide in it only when you crouch.',[('a','Little fountains that grow into each other.'),('b','Combed flat by the wind, like a wave.'),('c','A low, rough carpet.')],1),
('beard','Beard grass','Pale plumes here and there, alone or in small groups. You can hide in it only when you crouch.',[('a','A fountain of slim feathers.'),('b','Stems that bend over, with the hair hanging down like a beard.'),('c','Long silver hair that lies over the ground.')],1),
('mound','Termite mound','Hard towers of red earth, one to three together on the dry ground. You cannot walk through them.',[('a','Pointed towers grown together, like a small castle.'),('b','One thick, crooked chimney with holes.'),('c','A family of earth mushrooms with rain caps.')],1),
('gold','Gold butterfly','It lives on the plain. It flies in loops, lands with its wings shut, and takes off when you come close.',[('a','Broad wings with cream spots.'),('b','Ragged, hooked wings.'),('c','A long, pale glider.')],0),
('blue','Blue butterfly','For the green meadow and the lakeside.',[('a','Small and round.'),('b','With two tails.'),('c','Large, with a pale band.')],0),
('white','White butterfly','For the green meadow, sometimes a little way onto the plain.',[('a','Broad, with dark tips.'),('b','Long and narrow.'),('c','Angular, with green edges.')],0),
('hop','Grasshopper','It jumps away when you come near. At night it sits and rubs its legs together to sing.',[('a','Short and bright green.'),('b','Straw brown. It shows blue wings when it jumps.'),('c','Long and slender, with a pointed head.')],0),
('drag','Blue dragonfly','It hangs still over the water, then shoots away. Some sit on the reeds.',[('a','Slim, all blue.'),('b','Short and broad, light blue and brown.'),('c','Extra long, with a green chest.')],0),
('damsel','Damselfly','The small, quiet cousin of the dragonfly. It stays low by the reeds.',[('a','Thin, bright turquoise.'),('b','Dark blue wings.'),('c','Green, with white wing tips.')],0),
('water','On the water','They never leave the water.',[('a','Water strider. It slides in short pushes and leaves a ring.'),('b','Water boatman. It rows with two long legs.'),('c','Whirligig beetle. It turns in circles all day.')],0),
('fire','Fireflies','Only at night. They glow slowly on and off by the lake, over the water, over the tall grass and here and there on the plain.',[('a','A small spark.'),('b','Larger, with a wider glow.')],0)]
sec=''
for k,t,d,o,plant in D:
    figs=''.join(f'<figure><img src="{k}_{c}.png" alt="{t}, option {c.upper()}"><figcaption><b>{c.upper()}</b><br>{w}</figcaption></figure>' for c,w in o)
    size='' if k=='fire' else f'<img class="size" src="{k}_size.png" alt="{t} options at game size beside the survivor"><p class="note">Game size beside the survivor, in the order A, B, C</p>'
    sec+=f'<section><div class="in"><h2>{t}</h2><p>{d}</p><div class="opts">{figs}</div>{size}</div></section>\n'
html=f'''<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><title>Gold Plains plants and insects</title>
<meta name="claude:search" content="Pixel art plants and insects for the area Gold Plains in the game Beyond the Reef. A golden plain with a lake edge to walk through, with moving insects, a night button and buttons that swap the versions, then drawn options for each plant and insect.">
<meta name="viewport" content="width=device-width,initial-scale=1">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Grandstander:wght@600;700&family=Karla:wght@400;700&display=swap">
{css}</style></head><body>
<header><div class="in"><h1>Gold Plains plants and insects</h1>
<p>Gold Plains is open and dry: a few loose islands of tall gold grass, with red grass and white beard grass here and there, and red earth with termite mounds in the north-west. Walk east and the gold turns into the green meadow and the lake.</p>
<p>The tall grass, trees, rocks, ferns and flowers are the game's own, at the game's own size. The red grass, beard grass, mounds, velvet leaf, tumbleweed and all insects are new. The reeds and lilies are earlier lake drafts. The reeds now have new feet, so they grow out of the mud and the water.</p></div></header>
<div class="scene"><canvas id="c" width="1920" height="1080" aria-label="A golden plain with a lake that you can walk through, with moving insects"></canvas></div>
<div class="walk"><div class="in"><p id="how"><b>Walk with WASD or the arrow keys, run with Shift.</b> On a phone, hold a finger where you want to go. Everything opens mixed. The buttons show one version at a time. <b>Fewer plants</b> and <b>More plants</b> change how much grows here.</p>
<div class="bar" id="go"></div><h2 class="sm">Plants</h2><div class="bar" id="plants"></div><h2 class="sm">Insects</h2><div class="bar" id="insects"></div></div></div>
<main>{sec}
<section><div class="in"><h2>Three extras</h2><div class="opts"><figure><img src="velvet.png" alt="Velvet leaf"><figcaption><b>Velvet leaf</b><br>Soft, silver-green leaves close to the ground, in the shade of the lone trees.</figcaption></figure><figure><img src="tumble.png" alt="Tumbleweed"><figcaption><b>Tumbleweed</b><br>My own idea. A dry ball of twigs that the wind rolls over the plain. It stops when the wind drops.</figcaption></figure><figure><img src="other.png" alt="Four other dragonflies"><figcaption><b>Other dragonflies</b><br>Brown, green, copper and violet, a few between the blue ones.</figcaption></figure></div></div></section>
<section><div class="in"><h2>Next to the game's own things</h2><p>From left to right: survivor, tall grass, <b>red grass</b>, <b>beard grass</b>, fern, <b>velvet leaf</b>, <b>termite mound</b>, rocks, <b>tumbleweed</b>, <b>gold butterfly</b>, <b>grasshopper</b>, berry bush, <b>blue dragonfly</b>. The new ones are in bold. The grey row checks that shape and lightness are enough to tell them apart.</p></div><div class="in" style="padding-top:0"><img src="set.png" alt="New pieces in a row with existing game pieces, in colour and in grey"></div></section></main>
<footer><div class="in"><h2>Which ones do you want?</h2><p>For each plant and insect, name one letter, several letters, or "mixed". Say yes or no to the velvet leaf, the tumbleweed and the other dragonflies. If you like it as it opens, just say "all as it opens".</p><p>My favourite is everything mixed. If you want only one of each, I would take red grass A, beard grass A, termite mound A, gold butterfly A, blue butterfly B, white butterfly B, grasshopper B, blue dragonfly C, damselfly B, the water strider (A) and firefly B.</p><p>Nothing has been added to the game.</p></div></footer>
<script src="walk-data.js"></script><script src="walk.js"></script></body></html>'''
open(sys.argv[1],'w',encoding='utf8',newline='\n').write(html)
