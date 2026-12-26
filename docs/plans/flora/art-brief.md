ART BRIEF: PLANTS AND SMALL ANIMALS FOR EVERY AREA (26 December 2026)
For a Sonnet drawing chat on Biscu's PC. These are DRAFTS for Biscu to judge; nothing goes into the game in this job.
Reasons, real-life models and sources: the Claude Doc "Plants and small animals per area". Areas: areas-plan/ (area-map.png, build-prompt-1).
BISCU'S GO (26 December, 19:03 his time): most of the list is fine, make the art, and give creative options. He has not read every line, so he
judges the pictures. The areas themselves still wait for his final OK.

HOW TO WORK
- Before drawing a plant, look at one or two real photos of it. The doc links describe most of them, but some only name the plant.
- One batch per chat, in the order below. Don't wait for Biscu between batches: show a batch, finish, the next fresh chat starts the next one.
  His go covers all eight batches. Only if he dislikes the style of an earlier batch, stop until that is settled. Follow what he already picked. Work only in D:\Monkey Island\art-lab\flora\<batch>\.
  No game file, branch, commit or exe. Test windows, if any, on --screen 0.
- DON'T DRAW ANYTHING TWICE (Biscu's rule). Look first in art/plants, art/shore, art/movers, art/wood of the newest branch (draft PR 93 or
  later), the gallery https://claude.ai/artifact/TYD6RAQrU6g1UEUQfgyMtw and D:\Monkey Island\art-lab\. "REUSE" below = take that picture, fix
  only what is named. Biscu has not picked from that gallery yet, so show a reused option as "from the gallery, number N".
- Draw with Aseprite scripts, no window: D:\aseprite\build\bin\aseprite.exe -b --script file.lua. Save .aseprite and .png for each piece.
- Order: flat silhouettes of the whole batch side by side; redo any two that look alike; then tones; then the test scene.

SIZE (this trips people up: two pixel sizes exist)
- COARSE: 1 art pixel = 2 world units, shown 3x3. All plants, ground pieces, trees, rocks of art/rocks and flying insects. A standing
  survivor is about 17 COARSE pixels tall.
- FINE: 1 art pixel = 4/3 world units, shown 2x2. People and walking animals. A standing survivor is 26 FINE pixels tall.
- So "26 art pixels" is the FINE number. Every size below says which one it uses. Never resize or rotate a picture by script.
- A plant stands on the bottom middle of its picture.

LOOK
- Angled view from above, light from the upper left. 4 or 5 tones. Shadows lean blue-green, lights lean yellow.
- NO dark outline and no ink on plants. The edge is the plant's own darkest leaf tone, broken where light hits. Compare with the older mossy
  rock groups (rock_group_1, rock_group_2), which Biscu likes. No black (#171319 and darker) anywhere in a plant.
- Clear leaf clumps, no single-pixel noise. A plant must be readable as a flat silhouette at game size.
- Ground contact: a soft contact shadow, colour #0a140c at alpha 60, 1 to 3 pixels high under the plant, like fern_1.png. Every other pixel
  is fully solid. Nothing may look pasted on: 2 or 3 leaf or sand pixels break the bottom edge.
- Brightest tone under 5% of a plant; flowers are 2 to 4 pixels each, never a big blob.
- Quieter than anything you can pick up (stone, flint, wild_carrot, wild_pumpkin, berry_bush). No ink rim, no shine.

RULES THAT KEEP THE GAME CLEAR
1. RED OR ORANGE ROUND DOTS ARE BERRIES. No plant here gets round red, orange or violet dots on a green bush. Red only as pointed spikes
   (heliconia), a flat mat (red rock moss) or a leaf rosette (bromeliad).
2. ONLY TALL GRASS HIDES PEOPLE. A plant that doesn't hide must not look like it does: at most 9 COARSE pixels high (half a survivor) and
   with ground showing through, unless its line says otherwise. In Gold Plains, White Sands and Boulder Fields this is strict.
3. RED-TIPPED POINTED BUSHES ARE THE THORN HAZARD (dangers prompt 1). The fan palmetto and the cactus stay blunt and have no red tips.
4. YELLOW-BLACK DOTS ARE WASPS. No insect here uses yellow with black.
5. Mushroom glow is decoration: only a few pale pixels, no light around it.
6. COLORBLIND PLAYERS: never rely on red against green alone. Two plants, or a flower and the leaf or ground behind it, must also differ clearly in
   lightness AND shape. Turn every test scene to grey: can you still tell each plant from its neighbour and from the ground? If not, change the
   lightness. Known weak spots: pinepink and fireweed (their middle pink is as light as the ground, so let the pale pink #cf86b0 and the dark stem
   carry them), heliconia (light orange edges on dark leaves), glasswort (red tips darker than the green), red_grass (dark, low and thin next to
   pale, tall, dense gold grass, because one hides you and the other doesn't).

PATCHES, NOT CONFETTI
Biscu dislikes small things spread evenly. So for each plant draw a clump picture, a smaller one and a loose single, and show them in a test
scene as one or two big connected patches with a reason (under a tree, along a rock, at the wave line) with calm empty ground between.

CREATIVE OPTIONS (Biscu asked for them)
- Every plant and animal gets THREE options, A, B and C, each a really different design (shape, growth, mood), never only another colour:
  A = as described below. B = the same plant, bolder: a stronger or stranger silhouette. C = your own idea that fits the area just as well;
  it may be another real plant or animal of such a place, or something slightly odd that could only grow on this island.
- Draw A, B and C first as ONE picture each, in size L (animals: standing). C keeps every rule on this page: size limits, no berry dots, no thorn
  look, no hiding where it is forbidden.
- Mark your favourite and say why in one line. Then draw the M and S sizes, or the animal's other frames, for the favourite only. The other two
  are finished after Biscu picks them.
- Small ground pieces and reused pictures (needle_bed, pine_cones, lichen_1, wrack_line, recoloured butterflies) need two options, not three.
- Per area add ONE wild card nobody asked for: a plant, insect or tiny scene that would make somebody stop and look. One line on why.

SIZES of a plant: L = large clump, M = medium, S = single. _1 _2 _3 in the names below are these sizes, not the options.

FILE NAMES: options are <name>_a, <name>_b, <name>_c; the favourite's finished set is <name>_1, _2, _3. The build chat looks for the numbered names.

============================================================ BATCH 1: THE PINES
Ground #5d7556. Blue-green and copper. Foliage #1f4542 #2a574e #37685a #487a66 #5c8c72. Copper #5c2f22 #803f22 #a2592a #b48854.
1. bracken_1..3 (COARSE, L 26x14, M 18x11, S 11x8). Bracken fern: flat triangular fronds on thin stems, spreading sideways like tables. One
   third of the fronds is copper brown and dry. Not fern_1, which is a low green tuft: bracken is wider, layered, half brown.
   Stands: forest rim, clearings, round fallen trunks. May be 14 high: under the trees that is fine, it still shows ground through it.
2. fan_palmetto_1..3 (COARSE, L 24x15, M 18x12, S 12x9). Fans of blunt stiff leaves from one low middle, blue-green, one dead tan fan at
   the bottom. No trunk. Stands: in groups of 3 to 5 between pine trunks. 15 high only under trees.
3. needle_bed_1..3 (COARSE, ground piece, about 60x30, 44x24, 30x16). Copper carpet of fallen needles with a ragged dithered rim, a few
   cones on it. An odd connected shape, not an oval. Lies flat, under pines only.
4. pine_cones_1..2 (COARSE, 9x5 and 6x4). Two or three brown cones, scales as two tones. Lies on needle_bed.
5. pinepink_1..2 (COARSE, 8x9 and 5x8). One thin stem with 2 or 3 pink flowers (#a5588c #cf86b0), grass-like leaf. ONLY in the clearings with
   light, one patch per clearing. (The Pines' heart has no flowers.)
Animal: yellowthroat (FINE, 9x8; stand 2 frames, hop 2, fly 2). Small olive bird, yellow throat, dark eye band of 2 pixels. Sits on bracken
   and pops up when you come.
Test scene: dense pine heart in shade, and one clearing.

============================================================ BATCH 2: PALM COAST
Ground sand #c7ae7c to #d9c48f, grass with sand behind it. Lush green, white and yellow. Leaves #2f5f2c #4a7f32 #709552 #8aab60.
1. spider_lily_1..3 (COARSE, L 22x13, M 15x11, S 9x9). Long shiny strap leaves arching out, white flowers like stars with thin arms
   (#f4eeda, shade #cbd0c2). Stands: a ring in the shade at the feet of palms, 3 to 6 together. The plant to remember this coast by.
2. sea_grape_1..3 (COARSE, L 30x13, M 21x10, S 13x7). REUSE gallery "Beach plants" 5, wider. Low shrub with big round leaves, red veins
   and a few whole red-brown leaves (#5e2a2a #873a30). NO grapes drawn: they would read as berries. Stands: the green edge, in long hedges
   along the line where grass meets sand.
3. beach_sunflower_1..3 (COARSE, L 26x8, M 18x7, S 9x6). Flat carpet of small dark leaves, yellow daisies (#ffd56c) with a brown middle.
   Stands: open sand behind the palms, one big carpet, never dotted about.
4. beach_vine_3, beach_vine_4 (COARSE, 40x10, 30x9). REUSE beach_vine_1/2 and gallery "Beach plants" 1. Longer runners that point to the
   sea, round two-lobed leaves, violet flowers. Several must join end to end.
Animal: hermit_crab (FINE, 10x8; sit 1, hide in shell 1, walk 4). Borrowed snail shell in cream and brown, one purple claw. Must not look
   like the red game crab: the shell is two thirds of the picture. Walks under palms, pulls into the shell when you come close.
Test scene: palm grove with the newest palms (ask for them; not the old ones), open beach, green edge.

============================================================ BATCH 3: CRAB ROCKS
Ground #bba772, wet dark rocks. Low, fat and salty. Leaves #46563a #5f7a48 #86a060; reds #5e2a2a #873a30 #a95238; silver #8f9f86 #b4bfa2.
1. sea_purslane_1..3 (COARSE, L 28x6, M 18x5, S 10x4). Mat of small fat leaves on red stems, tiny pink star flowers (1 to 2 pixels,
   #cf86b0). Creeps out of cracks and along the foot of a rock.
2. glasswort_1..3 (COARSE, L 18x8, M 12x7, S 7x6). Upright jointed fingers, green at the bottom, tips turning wine red. Rim of the pools.
   Many blunt fingers, so it can't be read as grass or thorns.
3. buttonwood_1..2 (COARSE, 34x16 and 24x12). Wind-bent dwarf shrub, twisted grey-brown wood lying almost flat, silver-green leaves on
   one side only. One per rock group. The only taller plant here; half of it is bare wood, so nobody can hide in it.
4. pool_weed_1..3 (COARSE, 20x7, 14x6, 9x5). Olive and bright green weed hanging over a rock's wet edge. REUSE seaweed_1/2 as they are for
   the loose heaps on the beach.
Animals: rock_crab_small (FINE, 7x5; sit 1, run 2). Very dark green-black with dark red legs, in groups of 4 to 7 on the rocks, gone into a
   crack when you come. Half the size of the game crab and dark, so nobody chases it for food.
   pool_fish (COARSE, 4x2, 2 frames): a dark dash that darts in the pools.
Test scene: rock group with a pool, dark wet stone, one buttonwood.

============================================================ BATCH 4: WHITE SANDS
Ground #eadfb4, very light. Wide and empty on purpose, nowhere to hide. Straw #9a8d6c #b48854 #d9c48f #e6cc90; grey-green #6c7f70 #8f9f86 #b4bfa2.
1. sea_oats_1..3 (COARSE, L 20x20, M 13x18, S 7x16). Thin bent stems with flat drooping golden seed heads, a small tuft at the bottom. AT
   MOST 5 stems, 1 pixel wide, 3 pixels of sand between them: a person stays fully visible behind it. Stands only on dune tops, in one row.
   Must look nothing like tall_grass (dense, broad). If in doubt, fewer stems.
2. salt_cushion_1..3 (COARSE, L 20x8, M 14x6, S 8x4). REUSE gallery "Beach plants" 4. Grey-green cushion with sand blown up on its left
   side. Two or three together at the foot of a dune.
3. white_glory_1..2 (COARSE, 34x7 and 22x6). Thin runner with small leaves and white trumpet flowers with a yellow middle. Long single
   lines across bare sand, 1 per 3 screens. Different from Palm Coast's vine: thinner, more sand, white.
4. wrack_line_1..3 (COARSE, 44x6, 32x5, 20x4). Dry brown-gold seaweed with shell bits, left by the last wave. Pieces join into one long
   curved line along the water.
Animals: ghost_crab (FINE, 11x8; sit 2, run sideways 4, down the hole 2) plus ghost_hole (FINE, 7x4, a hole with thrown-out sand).
   Pale sand white, square body, eyes on stalks. Runs to its hole when you come.
   sanderling (FINE, 9x8; stand 1, peck 2, run 4, fly 2). Pale grey and white, black legs and bill. Flocks of 5 to 9 follow the waves down
   and run back up.
Test scene: dune with sea oats, empty beach, wave line. At least 80% of the ground stays bare.

============================================================ BATCH 5: BOULDER FIELDS
Ground #8f9892, cool and pale. Lichen grey, one strong red. Stone tones as rock_group_1.
1. red_moss_1..3 (COARSE, ground piece, L 34x16, M 22x11, S 12x6). Flat brick-red mat (#5e2a2a #873a30 #a95238) in a shallow stone dip, tiny white
   flowers in the middle, a grey rim. An odd shape following the stone. The mark of this area. Flat, no bush shape, so no berries.
2. rock_daisy_1..2 (COARSE, 14x8 and 8x7). Yellow daisies on thin stems, few leaves. In the soil at the foot of a rock, one side only.
3. cushion_moss_1..3 (COARSE, 14x5, 9x4, 6x3). Grey-green cushions with a pale frosted top. On stones and between gravel. Greyer than the
   moss you can pick up.
4. prickly_pear_1..2 (COARSE, 16x9 and 10x8). Low blue-green pads, one yellow flower, pale dots for spines. NO red fruit. On gravel in the sun.
5. lichen_1..3 (COARSE, 8x5, 6x4, 4x3). Flat overlay for rocks: pale yellow-grey and rust spots with ragged edges. Never on moss.
Animal: DON'T DRAW ONE HERE. The lizard has its own brief, animals/art-brief-lizard-and-turtle.md. Use its picture in the scene if it exists.
Test scene: stone row, gravel flat. Next to a picture of batch 3: nobody may mix the two up.

============================================================ BATCH 6: BROKEN WOOD (together with areas-plan/burnt-pieces.md)
Ground #7a7c56, ash and brown. New life after a fire. Draw burnt-pieces.md in its own order; items 1 to 3 below ARE its number 6, so
don't draw sprouts twice. If this is too much for one chat, make burnt-pieces.md a chat of its own, after this one.
1. fireweed_1..3 (COARSE, L 18x14, M 11x13, S 5x11). Thin stems with magenta flower spikes (#7c3f6a #a5588c #cf86b0), narrow leaves. Loose
   stand with ash showing through. The colour of this area. Up to 14 high, but see-through.
2. ash_fern_1..2 (COARSE, 10x8 and 6x6). Bright green young fronds, tips still rolled up, out of black ash. REUSE the idea of gallery
   "Ferns" 5, with fewer and thicker curls (its curls were too thin).
3. stump_shoots_1..2 (COARSE, 12x9 and 8x7). A bunch of fresh green shoots that sits on a burnt stump or trunk foot.
4. shelf_fungus_1..2 (COARSE, 8x7 and 5x4). Cream and tan shelves on a dead trunk, for standing trunks and logs.
Animals: NONE, not even insects or birds, and none as option C or wild card (Biscu, 26 December). The wild card is a plant or a tiny still scene.
Test scene: burnt ground, snapped trunk, one patch of fireweed, wreck piece at the side.

============================================================ BATCH 7: OLD FOREST AND PALE WOOD
OLD FOREST. Ground #4c6640, under a dark roof, so pieces need light tones. Leaves #2f5f2c #4a7f32 #709552; accents #a95238 #d26f50 #eb9638.
1. heliconia_1..3 (COARSE, L 24x24, M 17x19, S 11x14). Big paddle leaves and hanging zigzag flowers in red and orange, pointed like claws.
   In light gaps, 2 or 3 together. Forest only, so its height is fine.
2. bromeliad_1..3 (COARSE, 13x9, 10x8, 7x6). Rosette of stiff leaves, red in the middle, green outside. SITS ON trunks, forks and fallen
   logs, not on the ground. One seen from the side for trunks, one from above for logs.
3. glow_shroom_1..2 (COARSE, 10x6 and 6x4) + _night versions. By day pale grey-brown caps in a row on rotten wood; by night the caps are pale
   green (#bfe8b0, two tones). Not the pink ring of the Mushroom landmark.
Animals: morpho (COARSE, 9x7, 3 frames: open bright blue #3f7fb0 #6fb2d6, half, shut brown). It blinks blue and brown as it flies. One at a time.
   leaf_ant (COARSE, 3x2, 2 frames): a green leaf bit with a dark dot under it; the trail is made of many, so show 20 in a line to a hole.
PALE WOOD. Ground #a3b272 (lighter since 26 December). White, cream and pale green; white flowers only, as in the area plan.
4. swamp_orchid_1..2 (COARSE, 14x17 and 9x14). Tall stem with 3 to 5 flowers, white outside, soft brown inside, broad folded leaves. Groups
   of 2 or 3 in the shade of the dense heart.
5. water_fern_1..3 (COARSE, L 22x12, M 15x10, S 9x7). Upright leathery fern, new fronds pale pink-bronze. Damp places, dense heart. Upright and
   single-feathered, not flat like bracken.
6. bark_curls_1..3 (COARSE, 15x5, 10x4, 6x3). Peeled sheets of cream and pinkish paper bark rolled at the ends. At the foot of pale trunks.
   Must not look like the cloth or paper you can pick up: always several strips, half covered by grass.
Animal: woodpecker (FINE, 9x13; cling 1, knock 2, fly 2). Black and white barred back, tan face, dull red cap. On trunks in Pale Wood and The
   Pines, never in Broken Wood.
Animal: white_moth (COARSE, 6x5, 2 frames). Soft white, two grey pixels. Small groups in the sun spots.
Test scenes: under the Old Forest roof by day and by night; the pale heart with its light shade.

============================================================ BATCH 8: GOLD PLAINS, BERRY MEADOW, LAKESIDE
GOLD PLAINS. Ground #c2b468 (lighter since 26 December). No flowers.
1. red_grass_1..3 (COARSE, L 24x9, M 16x8, S 9x6). Low rust-red grass (#803f22 #a2592a #b48854) with hanging seeds, thin and see-through. As a
   belt round a field of tall grass, about one third of its width. At most 9 high: red grass never hides you, gold grass does.
2. beard_grass_1..2 (COARSE, 14x9 and 8x8). Thin stems with fluffy white heads. In the short-grass part, a few big patches.
3. termite_mound_1..3 (FINE, solid thing like a rock: 22x30, 17x22, 12x13). Red-brown earth, two or three uneven towers, soft ridges, grass at
   the foot. In the dry earth near Table Rock, 1 to 3 together. A solid piece without a dark ink outline.
Animals: grasshopper (COARSE, 4x3, 2 frames), straw and green; jumps up at your own feet in dry grass.
   butterfly_gold_1..2 (COARSE, 7x6): REUSE butterfly_1/2 in warm orange-brown, without black.
BERRY MEADOW. Biscu calls it perfect: NO new plants.
4. butterfly_blue_1..2, butterfly_white_1..2 (COARSE, 7x6): REUSE the shape of butterfly_1/2, small pale blue and cream.
   hummingbird (FINE, 9x8; hover 2, dart 1). Green back, violet throat, wings as a light blur of 3 solid pixels. Stands still in the air at flowers.
LAKESIDE. Biscu calls it perfect: NO new plants. The reeds, willow and lilies belong to forest-plan/build-prompt-4-the-lake.md.
5. dragonfly_blue_1..2 (COARSE, 9x7): powder-blue body, clear wings held flat. REUSE dragonfly_1/2 (7x6) and make the blue clearer.
   dragonfly_sit_1 (COARSE, 8x6): the same one sitting on a reed tip.
   dragonfly_brown_1..2 (COARSE, 8x6): the brown female, close over the water.
   damselfly_1..2 (COARSE, 6x5): needle-thin, bright blue-green, wings shut upright when it sits.
   water_strider_1..2 (COARSE, 6x4): four long legs, pale dents in the water at the feet.
   firefly_1..2 (COARSE, 2x2 and 3x3): yellow-green point, night only, over the shore grass.
Test scenes: a gold field with a red belt and a mound; the meadow with all insects; the lake sketch (forest-plan/5-lake.png) with its insects by day
and by night.

============================================================ WHAT TO DELIVER, PER BATCH
1. One gallery page as an artifact, "Beyond the Reef: plants of <area>": for each plant options A, B, C side by side with
   big letters, at game size and three times, the favourite marked, then the wild card, then the test
   scene at 1920x1080 with a survivor in it, using the area's ground colour and the newest trees. Dark plain page, crisp pixels, works on a phone.
2. One picture that puts the batch next to rock_group_1, a tree, berry_bush, tall_grass_1 and the game crab. Does it look like one set? Can you
   mistake it for food, a hiding place or a danger? If yes, redraw it. Show the same picture in grey beside it.
3. Files in D:\Monkey Island\art-lab\flora\<batch>\ and copies in the project files, flora/drafts/<batch>/.
4. A short message with the link: Biscu answers with plant and letter, such as "bracken B, palmetto A"; mixes are welcome. Leave the thread open.

============================================================ FOR THE BUILD CHAT LATER (not part of drawing)
- All of this is only for looks. Nothing can be picked up, nothing blocks except termite_mound (like a rock). Every basic material stays where it is.
- Plants go in as pieces of scripts/islands/groups.gd, per area. scenery.gd packs its pieces into one 512x512 sheet without checking
  that they still fit: today they fill about 211 of its 512 rows, so measure again after adding these.
- Insects use the flyers in scenery.gd (at most FLYERS_MOST = 40 on a screen, drawn on each PC by itself, nothing sent).
- FAIRNESS: small animals react only to your own survivor, or to survivors you can already see. Otherwise a bird flying up or a jumping
  grasshopper would give away somebody hidden in tall grass or crouching. If Biscu ever wants that on purpose, it is its own decision.
- Calm effects ON: no flocks, no jumping insects; butterflies and dragonflies stay slow or off.
- The game crabs (food) are found along the whole coast, most in Crab Rocks (area plan). rock_crab_small, ghost_crab and hermit_crab are
  extra and can't be caught, unless Biscu decides otherwise.
