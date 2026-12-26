"""Writes index.html from the piece PNGs. Run: python -I page.py"""
import os
from PIL import Image
here = os.path.dirname(os.path.abspath(__file__))

def fig(name, k, label=None):
    w, h = Image.open(os.path.join(here, name + ".png")).size
    return ('<figure><div class="g"><img src="%s.png" width="%d" height="%d" alt="%s" style="aspect-ratio:%d/%d"></div>'
            '<figcaption>%s</figcaption></figure>') % (name, w * k, h * k, name, w, h, label or name)

def sec(title, note, figs):
    return '<h2>%s</h2><p>%s</p><div class="row">%s</div>' % (title, note, "".join(figs))

body = [
 '<h1>Beyond the Reef: burnt and crash pieces</h1>',
 '<p>Drafts for Broken Wood. Nothing is in the game yet. Tap a picture to see it full size.</p>',
 '<h2>The scene at game size (1920 x 1080)</h2><a href="scene.png"><img class="wide" src="scene.png" alt="burnt scene"></a>',
 '<p>The plane body, tail, cockpit, suitcase and scraps are the ones already in the game. Everything else is new.</p>',
 '<h2>The same in grey</h2><a href="scene_grey.png"><img class="wide" src="scene_grey.png" alt="burnt scene in grey"></a>',
 sec("1. Charred trees", "Two small and two medium. Same trunk widths as the living trees, with the soft-fold foot.",
     [fig("charred_tree_%s" % n, 3) for n in ("small_1", "small_2", "medium_1", "medium_2")]),
 sec("The big tree: pick A, B or C", "My pick is A.",
     [fig("charred_tree_big_a", 3, "A: broken giant"), fig("charred_tree_big_b", 3, "B: split and hollow"), fig("charred_tree_big_c", 3, "C: two raised arms")]),
 sec("2. Snapped trunks", "Stump and crown are also saved apart.", [fig("snapped_trunk_1", 3), fig("snapped_trunk_2", 3)]),
 sec("3. Burnt logs and stumps", "", [fig(n, 3) for n in ("burnt_log_1", "burnt_log_2", "burnt_stump_1", "burnt_stump_2")]),
 sec("4. Burnt ground", "Three shapes that overlap into bigger ones: dark middle, grey ash, dry grass at the rim.",
     [fig("burnt_ground_%d" % i, 3) for i in (1, 2, 3)]),
 sec("5. Burnt grass and bush", "", [fig(n, 3) for n in ("burnt_grass_1", "burnt_grass_2", "burnt_grass_3", "burnt_bush_1")]),
 sec("7. Crash scar", "Start, a middle that repeats, and the end with the heap of earth.",
     [fig("crash_scar_%s" % n, 3) for n in ("start", "mid", "end")]),
 sec("8. The torn wing: pick A, B or C", "My pick is A. About six survivors long.",
     [fig("wreck_wing_torn_a", 2, "A: lying flat"), fig("wreck_wing_torn_b", 2, "B: stuck in the ground"), fig("wreck_wing_torn_c", 2, "C: snapped in two")]),
 sec("8. Engine, propeller, cables", "", [fig(n, 2) for n in ("wreck_engine_buried_1", "wreck_prop_bent_1", "wreck_cables_1", "wreck_cables_2")]),
 '<h2>Weak points</h2><ul>'
 '<li>A survivor standing against the dark trunks or burnt ground is hard to see, more so in grey.</li>'
 '<li>The crash scar only runs left to right. From far off it can look like a dirt road.</li>'
 '<li>The new wing and engine are freshly broken and soft-edged. The old plane pieces have dark outlines and vines, so they do not quite match.</li>'
 '<li>The charred bark is quite regular, like tiles.</li>'
 '<li>The burnt grass is small and reads as dark scribble from far off.</li></ul>',
 '<h2>What should change?</h2><p>Say for example "tree C, wing A, ash lighter".</p>',
]
css = ('body{margin:0;background:#1d1b18;color:#e8e2d4;font:16px/1.45 system-ui,sans-serif}main{max-width:1200px;margin:auto;padding:16px}'
       'h1{font-size:22px}h2{font-size:18px;margin-top:32px}img{image-rendering:pixelated;max-width:100%;height:auto;display:block}'
       '.wide{width:100%}.row{display:flex;flex-wrap:wrap;gap:12px;align-items:flex-end}figure{margin:0;max-width:100%}'
       '.g{background:#7a7c56;padding:12px;border-radius:6px}figcaption{font-size:13px;color:#b9b2a2;margin-top:4px}')
open(os.path.join(here, "index.html"), "w", encoding="utf-8").write(
 '<!DOCTYPE html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">'
 '<title>Burnt and crash pieces</title><meta name="claude:search" content="Pixel art drafts for a game area that burned: charred trees, logs, scorched ground, a ploughed crash scar and plane wreck parts. Shows each piece with a label, a full scene at game size and the same scene in grey."><style>%s</style></head><body><main>%s</main></body></html>' % (css, "".join(body)))
