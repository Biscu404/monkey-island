# Beyond the Reef: palms, rocks, wood and water places

You draw options for Beyond the Reef, a multiplayer survival game on a tropical island (Godot, angled top-down pixel art). Biscu, who makes the game, will pick from your options and is a very harsh critic. You only draw options; you do not put anything into the game. This batch is what players see first after the crash: the beach and what lies around on it.

## The look

The target is the plane wreck, the sea with its foam, the new fishes and the new giant trees. Everything else must look as if the same person drew it on the same day. Open these pictures before you draw anything (folder `D:\Monkey Island\art-lab\_reference\`):

- `liked-plane-zoomed.png`, `liked-plane-body.png`, `liked-plane-cockpit.png`: the best guide for any solid object.
- `liked-sea-right-half.png`: the right half is the sea Biscu likes. The left half is the old sea.
- `liked-trees.png`: the new trees, the best guide for leaves and bark.
- `game-beach.png`, `game-meadow-top-half.png`: real game screenshots to test against. In the meadow picture use only the top half (y 0 to 719).

Rules:

1. **Camera.** Looking down at an angle: you see the front and the top of a thing. Things stand on the bottom middle of their picture.
2. **Scale.** Two pixel sizes exist. FINE: 1 art pixel = 4/3 world units, shown as 2x2 screen pixels; a standing survivor is 26 pixels tall. COARSE: 1 art pixel = 2 world units, shown as 3x3 screen pixels; a survivor is 17 pixels tall. The plane, people, animals and all solid objects are FINE. Trees, palms, leafy plants, ground and water are COARSE. Never scale a sprite by any other number, never rotate one by script, never blur.
3. **Light** comes from the upper left. The top and left faces are light, the lower right is dark. The picture may be mirrored in the game, so keep the strongest light on the TOP.
4. **Outline.** Solid objects have a one pixel ink outline (#1e181e), never pure black. It breaks: where strong light hits the top edge, replace it with the lightest tone or leave it out. Inside lines use the darkest tone of that material, not ink. Leafy things have no ink outline; their dark underside gives them their edge.
5. **Shading.** Four or five tones for each main material. Shadows shift toward blue-purple or red, lights toward yellow. Shade by form (planes, clumps, folds), never as a soft glow around the edge. Dither only in small checker patches between two neighbouring tones, mostly on foliage, sand, rock and water.
6. **Shape.** Irregular and a little broken: chipped, torn, bent, leaning. No perfect circles, no perfect symmetry, no smooth domes, no plain rectangles. It must be readable as a solid black silhouette.
7. **Story detail.** Each thing carries two or three marks of the island: rust, a patch, a vine, sand at the foot, a crack, a knot, salt bleaching. Two or three, not ten.
8. **Colour.** Warm, lively, slightly greyed tropical colours. Not neon, not washed out, not cartoon. The brightest tone covers under 5% of a sprite.
9. **Not cute.** No big heads, no big eyes, no round toy shapes.
10. **Left out of the file:** the shadow on the ground, wind, fire glow. The game draws those. Background transparent, no half-transparent pixels.

Colours (also in `_reference\beyond-the-reef.gpl`). Use these. You may add at most four in-between tones for one asset if a ramp has a gap:

- Ink (outline): #171319 #1e181e #302628
- Cream metal, cloth, bone: #75736f #a29c8c #c9c0a6 #cbd0c2 #f4eeda
- Rust, clay, orange: #5c2f22 #803f22 #a2592a #c45a2a #e87828
- Deep red: #3a2028 #5e2a2a #873a30 #a95238 #d26f50
- Wood and leather: #2e1f16 #453120 #5d3f29 #8a623c #b48854 #e6cc90
- Sand: #9a8d6c #ae9468 #c7ae7c #cebd92 #d9c48f
- Tree leaves, olive: #203426 #2a4232 #3c5634 #526a3e #6c7e4a #8c9a58
- Tree leaves, blue-green: #121f1f #1f4542 #2a574e #37685a #487a66 #5c8c72
- Ground plants and vines: #1f4228 #2f5f2c #4a7f32 #709552 #8aab60
- Stone: #292824 #46453e #68665c #7c796c #8a8676 #a4a090
- Steel, flint, glass: #343a48 #2b4452 #45697a #6a7589 #9ba7b6 #a8ccc8
- Sea: #0e3242 #224860 #3f8088 #64a79f #8bc3b0 #dbf0e6 #edf7ed
- Wet sand: #735738
- Skin and hair (today): #342820 #8c664e #aa8062 #5d3f29 #3e2c1d
- Fire and tiny accents: #ffd56c #eb9638 #e87828 #ac473c

## How to work

- You run on Sonnet 5.6. Do all of it in this chat, without helper agents. Biscu is away, so do not ask questions; choose, and say what you chose.
- Work only in `D:\Monkey Island\art-lab\2-beach-rocks-water\` (create it). Change no file of the game, no branch, no commit, no pull request. Other chats are using `D:\Monkey Island` and its worktrees: read there, never write. The newest art and code are in `D:\Monkey Island\.claude\worktrees\overnight` (if it is gone, use `D:\Monkey Island`).
- Draw with Aseprite scripts, no window: `D:\aseprite\build\bin\aseprite.exe -b --script yourfile.lua`. `tools\plane_art.lua` and `tools\big_trees.lua` in that worktree show how the liked art was made: read the helper functions at the top of the one that fits, not the whole file. Copy what helps into your own script. Place pixels on purpose, row by row or by shaped clumps; do not stack ellipses and rectangles and call it done.
- Save the `.aseprite` source and a PNG for every option: `<asset>_<number>.aseprite` and `<asset>_<number>.png`, numbers 1 to 6.
- Order for each asset: (a) all 6 silhouettes in one flat colour, side by side; if two look alike or one cannot be recognised, redo it; (b) three-tone shading; (c) full tones, broken outline, story marks; (d) test in the game picture.
- Test picture: paste the sprite on `game-beach.png` and `game-meadow-top-half.png` with nearest-neighbour scaling (FINE x2, COARSE x3), next to the survivor already in the picture, with a simple soft dark ellipse as its shadow. Put a crop of the plane next to it at the same size. Look at the picture yourself at 100% and at 300%.
- Then judge each option as a harsh critic. Score 1 to 5: silhouette, light, material, belongs beside the plane, different from the other options. Anything under 4 is redrawn, up to three rounds. If an option is still weak after three rounds, keep it and say so on the page. Do not hide it.
- Options differ in design (shape, build, age, material, mood), never only in colour.
- Keep the chat small: read only what you need, send long output to a file, finish and show one asset before starting the next. If you run low, stop after a finished asset and list what is left.

## What to deliver

1. One gallery page, published as an artifact titled "Beyond the Reef: palms, rocks, wood and water places". One section per asset, in the order below: today's picture first (marked "Now"), then options 1 to 6 with big numbers, each on real game ground at game size and at three times that size, with one short line saying what makes it different. Mark your own favourite and say why in one line. Dark plain page, crisp pixels (`image-rendering: pixelated`), pictures built into the page, works on a phone.
2. A message in your thread with the link, attached to the message, asking Biscu to answer with asset name and number, such as "palm 3, boulder 5". Mixes are welcome ("body of 2, hat of 6").
3. Leave the thread open. Nothing goes into the game until Biscu picks. After the picks, a new chat draws the remaining frames, states and matching pieces and puts them in the game.

## What to draw

### 1. Coconut palm

Now: `art\palm.png` 64x64 and `art\trunks.png`, both from 16 December, the oldest pictures left in the game; also the big palms in `game-beach.png`. Blurry fringed leaves, a stiff stacked trunk. New size: COARSE, about 80 wide and 95 tall, crown and trunk on separate layers.

The crown is 8 to 11 separate fronds with a lit spine, a dark underside and gaps of sky between them. The trunk is ringed, curved and thicker at the foot, with sand around it. Coconuts sit at the crown. `planned-palms.png` shows an earlier plan for three kinds; option 1 follows its coconut palm.

1. The planned coconut palm: even crown, soft curve.
2. Wind-bent: trunk leaning far to one side, all fronds blown the same way.
3. Old giant: tall, thin, a skirt of dead brown fronds under a small crown.
4. Heavy: short thick trunk, wide drooping crown, many coconuts.
5. Storm-broken: half the crown gone, one snapped frond hanging, scars on the trunk.
6. Twin: two trunks from one foot, one tall and one short.

### 2. Boulder group

Now: `art\rocks\rock_group_1.png` 40x29, `rock_group_2.png`. Smooth grey domes. New size: FINE, about 60x44.

Players hide behind these. Rock has flat broken faces with hard edges between light and dark, not a gradient. Warm grey, moss on top, sand or grass at the foot.

1. Split block: one big boulder cracked in two.
2. Slabs: tilted flat layers leaning on each other.
3. Sea-worn: rounded but pitted with holes, a pale salt line, barnacles.
4. Volcanic: dark, sharp, columns like broken teeth.
5. Overgrown: half under moss and vines like the plane.
6. Balanced: a large stone resting on two small ones.

### 3. Low rocks

Now: `flat_rock.png` 33x15, `rock_pile.png` 25x20, `pebbles.png` 13x7. New size: FINE, about 50x23, 38x30 and 20x11.

Draw the three together as one set for each option, in one stone language.

1. Broken slabs.
2. River stones, smooth but faceted.
3. Volcanic shards.
4. Pale coral rock, full of holes.
5. Mossy forest stones.
6. Layered sandstone with warm bands.

### 4. Driftwood and fallen log

Now: `art\wood\driftwood_1.png` 27x14, `fallen_log_1.png` 39x13. New size: FINE, about 42x22 and 60x22.

One bleached beach piece and one forest log for each option, as a pair. Real wood: grain that follows the bend, splits, broken ends with a pale core.

1. Branching antler shape / log with a broken jagged end.
2. Smooth silver plank-like piece / log split along its length.
3. Twisted root ball / mossy log with shelf mushrooms.
4. Half buried in sand / log half sunk in earth and ferns.
5. With rope and a net scrap / log cut by an axe, stump end clean.
6. Worm-eaten and full of holes / hollow log you can see through.

### 5. Root tangle

Now: `art\wood\root_tangle.png` 27x19. New size: FINE, about 42x30.

It blocks a path until someone cuts it, so it must look like an obstacle.

1. Thick arching roots.
2. Thorny vines woven tight.
3. A fallen crown of dead branches.
4. Roots gripping a boulder.
5. Hanging vines and roots like a curtain.
6. Bamboo-like stems fallen crosswise.

### 6. Spring

Now: `art\spots\spring.png` 56x36. An even ring of equal grey stones, like a garden pond. New size: FINE, about 84x54.

Fresh water. The water uses the sea's tones, dithered between depths, with thin ripple lines and two or three sparkles. No even ring of stones.

1. Water running out of a crack in a rock face into a small basin.
2. A clear pool among tree roots.
3. A mossy hollow with ferns leaning over it.
4. A stepped spring: two small pools, one spilling into the other.
5. A deep blue hole with a pale sandy rim.
6. A muddy forest spring with one flat stepping stone.

### 7. Small water pool

Now: `art\spots\water_pool.png` 32x20, the same stone ring again. New size: FINE, about 48x30.

Rain water. It must look clearly smaller and poorer than the spring.

1. Water in the hollow of one flat rock.
2. A puddle in packed earth with cracked edges.
3. Water held in a giant fallen leaf.
4. A hollow stump full of water.
5. A bent piece of aircraft metal holding rain.
6. A rock pool with a pale salt rim.

### 8. Clay bank and mud wallow

Now: `clay_bank.png` 40x26, `mud_wallow.png` 44x26. New size: FINE, about 60x39 and 66x39.

Two pictures for each option. The clay is where people dig, the wallow is where boars lie. They must not be mistaken for each other.

1. Clean cut bank with layers / round wallow with hoof prints.
2. Slumped red bank / long body-shaped hollow.
3. Bank with finger marks and dug holes / wallow with standing water.
4. Bank under hanging roots / wallow with broken reeds.
5. Wet shining bank at water / dry cracked wallow.
6. Bank with pale and red bands / wallow against a rubbed tree root.

