# Beyond the Reef: plants, rivers and the lake

You draw options for Beyond the Reef, a multiplayer survival game on a tropical island (Godot, angled top-down pixel art). Biscu, who makes the game, will pick from your options and is a very harsh critic. You only draw options; you do not put anything into the game. This batch is everything that grows, and the fresh water. Plants on the ground stay quieter than the things you can pick up. Biscu is happy with the sea water as it is now: do not redraw it. Only rivers and the lake need water. Look at `_reference\planned-lake.png`: the lower half is an earlier sketch of the lake with willows, reeds, cattails, lilies, duckweed and algae. Keep its content and mood and draw it better.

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
- Work only in `D:\Monkey Island\art-lab\4-plants-rivers-and-lake\` (create it). Change no file of the game, no branch, no commit, no pull request. Other chats are using `D:\Monkey Island` and its worktrees: read there, never write. The newest art and code are in `D:\Monkey Island\.claude\worktrees\overnight` (if it is gone, use `D:\Monkey Island`).
- Draw with Aseprite scripts, no window: `D:\aseprite\build\bin\aseprite.exe -b --script yourfile.lua`. `tools\plane_art.lua` and `tools\big_trees.lua` in that worktree show how the liked art was made: read the helper functions at the top of the one that fits, not the whole file. Copy what helps into your own script. Place pixels on purpose, row by row or by shaped clumps; do not stack ellipses and rectangles and call it done.
- Save the `.aseprite` source and a PNG for every option: `<asset>_<number>.aseprite` and `<asset>_<number>.png`, numbers 1 to 6.
- Order for each asset: (a) all 6 silhouettes in one flat colour, side by side; if two look alike or one cannot be recognised, redo it; (b) three-tone shading; (c) full tones, broken outline, story marks; (d) test in the game picture.
- Test picture: paste the sprite on `game-beach.png` and `game-meadow-top-half.png` with nearest-neighbour scaling (FINE x2, COARSE x3), next to the survivor already in the picture, with a simple soft dark ellipse as its shadow. Put a crop of the plane next to it at the same size. Look at the picture yourself at 100% and at 300%.
- Then judge each option as a harsh critic. Score 1 to 5: silhouette, light, material, belongs beside the plane, different from the other options. Anything under 4 is redrawn, up to three rounds. If an option is still weak after three rounds, keep it and say so on the page. Do not hide it.
- Options differ in design (shape, build, age, material, mood), never only in colour.
- Keep the chat small: read only what you need, send long output to a file, finish and show one asset before starting the next. If you run low, stop after a finished asset and list what is left.

## What to deliver

1. One gallery page, published as an artifact titled "Beyond the Reef: plants, rivers and the lake". One section per asset, in the order below: today's picture first (marked "Now"), then options 1 to 6 with big numbers, each on real game ground at game size and at three times that size, with one short line saying what makes it different. Mark your own favourite and say why in one line. Dark plain page, crisp pixels (`image-rendering: pixelated`), pictures built into the page, works on a phone.
2. A message in your thread with the link, attached to the message, asking Biscu to answer with asset name and number, such as "palm 3, boulder 5". Mixes are welcome ("body of 2, hat of 6").
3. Leave the thread open. Nothing goes into the game until Biscu picks. After the picks, a new chat draws the remaining frames, states and matching pieces and puts them in the game.

## What to draw

### 1. Lake water and bank

Now: one flat blue-green with a straight edge, see the top half of `planned-lake.png`. New size: COARSE, a scene 320x180 for each option.

Calm fresh water, from land to deep: a dark mud strip, a thin light line, light shallows with mud showing, a calm middle, a dark blue-green deep part with soft shapes and a few glints. The zones overlap with checker dots, never neat rings. No sea foam and no waves. Three frames of slow movement. Draw the scene so that it can be cut into repeating pieces later: bank, edge line, water surface.

1. Clear and shallow, stones visible on the bottom.
2. Dark forest lake, near-black deep part, strong mirror glints.
3. Green and overgrown, water almost tea-coloured at the edge.
4. Sandy bays between muddy banks.
5. Rocky shore, flat stones stepping into the water.
6. Misty morning mood: pale, quiet, few lines.

### 2. River

Now: the same flat water in a band. New size: COARSE, a scene 320x180 with one bend and one ford for each option, 4 frames.

You must see which way it flows and where you can cross. Flow lines follow the bend, water breaks white only around stones, the ford is pale and shallow. The bank belongs to the lake bank with the same number.

1. Clear stream over pebbles.
2. Deep and slow between undercut banks with roots.
3. Fast, with stones and short white breaks.
4. Wide and braided with small sand bars.
5. Jungle river, brown-green, leaves drifting.
6. Rock channel with small steps.

### 3. Willow

Now: does not exist yet. New size: COARSE, crown about 120x90, trunk below it, crown and trunk on separate layers.

Long hanging strands in clumps, light outside and dark inside, thick short trunk, leaning over water. You can stand under it. 3 slow sway frames.

1. Classic wide curtain.
2. Leaning far over the water, strands touching it.
3. Old and split, two trunks.
4. Tall and narrow, long thin strands.
5. Low and dense, like a tent with an opening.
6. Half bare, moss and hanging vines between the strands.

### 4. Reeds and cattails

Now: do not exist yet. New size: COARSE, reed clump about 30x34, cattail clump about 22x30.

Two pictures for each option, plus a test group of 12 along the bank. Pale feathery tops against dark brown heads, so you can tell them apart.

1. Straight and tall.
2. Bent by wind.
3. Dry and golden.
4. Dense dark green.
5. Broken stems, some lying in the water.
6. Mixed heights with young green shoots.

### 5. Water lilies and lotus

Now: do not exist yet. New size: COARSE, leaves 12x7 to 22x12, flowers 7x6.

Three leaves, a flower open and a bud for each option, plus a test group of 15. Seen at the game's angle: flat ovals with a notch, a light rim, a thin dark underside.

1. White flowers, round leaves.
2. Pink flowers, red-edged leaves.
3. Giant leaves with raised rims.
4. Small leaves in tight crowds.
5. Lotus: leaves and flowers standing above the water.
6. Yellow flowers, torn and eaten leaves.

### 6. Duckweed, algae and floating things

Now: do not exist yet. New size: COARSE, carpets about 48x24, small pieces 10x6.

For each option: a duckweed carpet with a ragged edge, an algae shape under water, and one floating extra.

1. Fine bright dots / soft cloud / a floating leaf.
2. Clumps / long ribbons / a mossy half-sunk log.
3. Broken carpet / dark blots / fallen petals.
4. Thick scum at the bank / threads / a feather.
5. Star-shaped plants / broad blades / seed pods.
6. Water ferns / tall weed bending with the flow / a twig raft.

### 7. Large bush

Now: `art\plants\bush_large_1.png` 35x25, `bush_large_2.png`. Round blobs. New size: COARSE, about 36x28.

Players hide in it. Build it like the new trees: overlapping leaf clumps, light on top, dark blue-green underneath, ragged edge.

1. Wide and low, three clumps.
2. Tall and pointed with upright leaves.
3. Broad tropical leaves with pale veins.
4. Dense small leaves with a dark opening.
5. Half dead: bare twigs on one side.
6. Flowering, a few pale red flowers.

### 8. Berry bush

Now: `art\spots\berry_bush.png` 32x24 and `berry_bush_empty.png`. New size: COARSE, about 32x26, full and picked.

You must see from far away whether it has berries. Two pictures for each option.

1. Red berries in hanging clusters.
2. Arching thin branches with berries along them.
3. Low and wide, berries on top.
4. Dark violet berries, blue-green leaves.
5. A small thorny shrub with orange berries.
6. Climbing over a rock.

### 9. Ferns and big leaves

Now: `fern_1.png` 22x10, `big_leaf_1.png` 23x20, `ground_leaf_1.png` 10x8. New size: COARSE, same sizes, up to 30% larger.

Draw the three together as one plant family for each option.

1. Classic arching ferns.
2. Split leaves with holes.
3. Long sword leaves.
4. Round leaves on stems, like taro.
5. Curling young ferns.
6. Broad banana-like leaves, torn by wind.

### 10. Tall grass

Now: `tall_grass_1.png` 29x19 with `tall_grass_edge_1.png`. New size: COARSE, about 32x26 and 23x14.

People hide in it. It is its own broad plant with wide blades, never small tufts stacked up. Test it as a patch of 12.

1. Broad bending blades, gold tips.
2. Reeds with feather heads.
3. Dense green cane.
4. Dry straw with dark roots.
5. Blue-green blades folded by wind.
6. Mixed heights with seed heads.

### 11. Low grass and flowers

Now: `grass_low_1.png` 14x7, `flowers_white.png` 12x10, `flowers_yellow.png`, `flowers_violet.png`. New size: COARSE, same sizes.

The carpet of the meadow. Two grass tufts and three flowers for each option; test 60 of them on the meadow picture. It must stay calm.

1. Fine blades, star flowers.
2. Clover-like, round flowers.
3. Broad short blades, bell flowers.
4. Dry tips, small daisies.
5. Mossy cushions, tiny dots of colour.
6. Sparse tufts, one tall flower each.

### 12. Beach plants and seaweed

Now: `beach_shrub_1.png` 21x14, `beach_vine_1.png` 27x11, `art\shore\seaweed_1.png` 32x8. New size: COARSE, same sizes.

Three pictures for each option. They grow on dry sand, so they are sparse with sand showing through.

1. Creeping vine with violet flowers.
2. Fleshy thick leaves.
3. Wiry dune grass clumps.
4. Grey-green salt bush.
5. Sea grape, round reddish leaves.
6. Dried out, half buried.

## Leave alone

The sea, the giant trees, the small tree of 25 December, palms (batch 2) and the farm crops.

The finished water plants belong to the lake build (project file `forest-plan/build-prompt-4-the-lake.md`): nothing here blocks walking, drinking or fishing.
