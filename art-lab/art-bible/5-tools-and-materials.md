# Beyond the Reef: tools and materials

You draw options for Beyond the Reef, a multiplayer survival game on a tropical island (Godot, angled top-down pixel art). Biscu, who makes the game, will pick from your options and is a very harsh critic. You only draw options; you do not put anything into the game. This batch is every tool, weapon and raw material in the game. Today's pictures are 16x16, in `art\items\` and `art\materials\`, and most were made before the game had its present style. Each picture is used three ways: on the ground, in the hand and in an item slot.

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
- Work only in `D:\Monkey Island\art-lab\5-tools-and-materials\` (create it). Change no file of the game, no branch, no commit, no pull request. Other chats are using `D:\Monkey Island` and its worktrees: read there, never write. The newest art and code are in `D:\Monkey Island\.claude\worktrees\overnight` (if it is gone, use `D:\Monkey Island`).
- Draw with Aseprite scripts, no window: `D:\aseprite\build\bin\aseprite.exe -b --script yourfile.lua`. `tools\plane_art.lua` and `tools\big_trees.lua` in that worktree show how the liked art was made: read the helper functions at the top of the one that fits, not the whole file. Copy what helps into your own script. Place pixels on purpose, row by row or by shaped clumps; do not stack ellipses and rectangles and call it done.
- Save the `.aseprite` source and a PNG for every option: `<asset>_<number>.aseprite` and `<asset>_<number>.png`, numbers 1 to 6.
- Order for each asset: (a) all 6 silhouettes in one flat colour, side by side; if two look alike or one cannot be recognised, redo it; (b) three-tone shading; (c) full tones, broken outline, story marks; (d) test in the game picture.
- Test picture: paste the sprite on `game-beach.png` and `game-meadow-top-half.png` with nearest-neighbour scaling (FINE x2, COARSE x3), next to the survivor already in the picture, with a simple soft dark ellipse as its shadow. Put a crop of the plane next to it at the same size. Look at the picture yourself at 100% and at 300%.
- Then judge each option as a harsh critic. Score 1 to 5: silhouette, light, material, belongs beside the plane, different from the other options. Anything under 4 is redrawn, up to three rounds. If an option is still weak after three rounds, keep it and say so on the page. Do not hide it.
- Options differ in design (shape, build, age, material, mood), never only in colour.
- Keep the chat small: read only what you need, send long output to a file, finish and show one asset before starting the next. If you run low, stop after a finished asset and list what is left.
- Each number is one design idea for the whole set, and every picture in the set is drawn for all six ideas. Biscu can still mix, such as "coconut 2, shell 5", so show the item's name under every picture.
- Draw every item named here. Each one gets its own drawing: no recoloured copies standing in for a different item.
- Also test each picture inside an item slot: a 54x54 screen pixel sand-coloured square (#cebd92), sprite scaled x2, and lying on sand and on grass at game size.
- Tools and weapons also get a test in the survivor's hand (an upright 26 pixel grey figure is enough): the grip must sit where a hand can hold it.
- Every set must pass one more test: all its pictures in a row, in black. If two items cannot be told apart, change their shapes.

## What to deliver

1. One gallery page, published as an artifact titled "Beyond the Reef: tools and materials". One section per asset, in the order below: today's picture first (marked "Now"), then options 1 to 6 with big numbers, each on real game ground at game size and at three times that size, with one short line saying what makes it different. Mark your own favourite and say why in one line. Dark plain page, crisp pixels (`image-rendering: pixelated`), pictures built into the page, works on a phone.
2. A message in your thread with the link, attached to the message, asking Biscu to answer with asset name and number, such as "palm 3, boulder 5". Mixes are welcome ("body of 2, hat of 6").
3. Leave the thread open. Nothing goes into the game until Biscu picks. After the picks, a new chat draws the remaining frames, states and matching pieces and puts them in the game.

## What to draw

### 1. Axes

Now: `fire_axe`, `flint_axe`, `stone_axe`. The fire axe has not been redrawn properly in a long time. New size: FINE, 24x24 for each item; the fire axe may be 24x28.

The fire axe comes from the plane and is the best find in the early game: a steel head with a pick at the back and worn red paint, clearly better than the two made by hand. Flint is sharp and dark, stone is heavy and blunt.

1. Fire axe with chipped red head, straight wooden handle; hand-made heads tied into split handles.
2. Fire axe scorched by the crash, handle wrapped in cloth; heads pushed through the handle.
3. Fire axe with a yellow handle and black grip; bent root handles.
4. Fire axe rusted, only the edge bright; heavy double rope wrap.
5. Fire axe with a long curved handle; long thin handles, small heads.
6. Fire axe with a cracked handle repaired with rope; handles of plane metal pipe.

### 2. Knife, spear and digging stick

Now: `flint_knife`, `flint_spear`, `flint_spear_held`, `digging_stick`. New size: FINE, 24x24 for each item; the held spear about 42x42 on the diagonal.

The digging stick must not look like a weapon.

1. Leaf-shaped points.
2. Jagged points.
3. Long narrow points.
4. Bone parts and flint.
5. Plane metal shard points.
6. Barbed fishing style.

### 3. Fire things

Now: `torch`, `torch_lit`, `torch_burnt`, `fire_bow`, `fire_bow_worn`, `tinder`, `charcoal`. New size: FINE, 24x24 for each item.

The lit torch shows only its own flame, no glow. Worn and burnt versions must be clear at a glance.

1. Grass-wrapped, natural.
2. Cloth-wrapped.
3. Bark bundles.
4. Resin-dripping and dark.
5. Rough forked sticks.
6. Metal and wire from the wreck.

### 4. Fishing and small tools

Now: `fishing_rod`, `hook_rod`, `snips`, `red_claw`, `rope_cutting`. New size: FINE, 24x24 for each item.

The hook rod has a red claw as its hook, and the snips are made of one: the claw must be recognisable in all three.

1. Straight cane.
2. Bent natural branch.
3. Bamboo-like joints.
4. Bone fittings.
5. Bound with bright cloth.
6. Metal from the wreck.

### 5. Pens and head band

Now: `pen`, `pen_charcoal`, `pen_red`, `pen_quill`, `head_band`, `feather_white`, `feather_red`, `feather_blue`. New size: FINE, 24x24 for each item.

The quill uses the white feather and the band can carry any of the three, so draw the feathers first.

1. Slim and clean.
2. Rough and hand-cut.
3. Big ragged feathers.
4. Curved feathers, wrapped grips.
5. Short stubby pens, small down feathers.
6. Decorated with thread and beads of shell.

### 6. Wood

Now: `branch`, `log`, `plank`, `resin`, `moss`, `husk`. New size: FINE, 24x24 for each item.

Resin is an amber lump with one bright glint. Moss is a clump, not a green ball.

1. Forked branch, round log, two planks.
2. Bent branch with a leaf, split log, one thick board.
3. Bundle of sticks, mossy log, stack of three.
4. Knotty branch, log with a bark strip off, boards with bark edge.
5. Driftwood-pale set.
6. Dark wet jungle-wood set.

### 7. Leaf to rope

Now: `palm_leaf`, `vine`, `dry_grass`, `fibre`, `rope`, `cloth`. New size: FINE, 24x24 for each item.

You must see the chain from leaf to fibre to rope. Cloth comes from the plane.

1. Loose and natural.
2. Everything folded and tied.
3. Everything rolled up.
4. Long and hanging.
5. Rough and frayed.
6. Neat and tight.

### 8. Stone, flint, steel and clay

Now: `stone`, `flint`, `steel`, `clay`. New size: FINE, 24x24 for each item.

Flint must never be mistaken for stone: near-black, sharp, pale crust, white glint. Biscu kept today's stone and steel over an earlier redraw, so option 1 stays close to them.

1. Close to today's, with better light.
2. Flat skipping stone, long blade flake, bent panel, thumbed clay lump.
3. Angular chunk, broken nodule, bolt and plate, clay slab.
4. Two stones, three flakes, torn sheet, clay ball with finger marks.
5. Pitted volcanic stone, leaf-shaped flake, twisted strip, wet red clay.
6. Banded stone, glassy lump, pipe piece, two-tone clay.

### 9. From animals

Now: `hide`, `leather`, `bone`, `tusk`, `fat`. New size: FINE, 24x24 for each item.

Raw hide and finished leather must be clearly different.

1. Stretched flat.
2. Rolled up and tied.
3. Folded with a ragged edge.
4. Hanging over a stick.
5. Fresh and rough.
6. Clean, cut and ready to use.

## Order if you run low

Axes, wood, stone, leaf to rope, knife and spear, then the rest.
