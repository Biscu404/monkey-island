# Beyond the Reef: camp and builds

You draw options for Beyond the Reef, a multiplayer survival game on a tropical island (Godot, angled top-down pixel art). Biscu, who makes the game, will pick from your options and is a very harsh critic. You only draw options; you do not put anything into the game. This batch is what players build and stand beside for hours. The house pictures in `_reference\planned-house-looks.png` show the warm wood Biscu has been shown for bigger bases; fit with it.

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
- Work only in `D:\Monkey Island\art-lab\3-camp-and-builds\` (create it). Change no file of the game, no branch, no commit, no pull request. Other chats are using `D:\Monkey Island` and its worktrees: read there, never write. The newest art and code are in `D:\Monkey Island\.claude\worktrees\overnight` (if it is gone, use `D:\Monkey Island`).
- Draw with Aseprite scripts, no window: `D:\aseprite\build\bin\aseprite.exe -b --script yourfile.lua`. `tools\plane_art.lua` and `tools\big_trees.lua` in that worktree show how the liked art was made: read the helper functions at the top of the one that fits, not the whole file. Copy what helps into your own script. Place pixels on purpose, row by row or by shaped clumps; do not stack ellipses and rectangles and call it done.
- Save the `.aseprite` source and a PNG for every option: `<asset>_<number>.aseprite` and `<asset>_<number>.png`, numbers 1 to 6.
- Order for each asset: (a) all 6 silhouettes in one flat colour, side by side; if two look alike or one cannot be recognised, redo it; (b) three-tone shading; (c) full tones, broken outline, story marks; (d) test in the game picture.
- Test picture: paste the sprite on `game-beach.png` and `game-meadow-top-half.png` with nearest-neighbour scaling (FINE x2, COARSE x3), next to the survivor already in the picture, with a simple soft dark ellipse as its shadow. Put a crop of the plane next to it at the same size. Look at the picture yourself at 100% and at 300%.
- Then judge each option as a harsh critic. Score 1 to 5: silhouette, light, material, belongs beside the plane, different from the other options. Anything under 4 is redrawn, up to three rounds. If an option is still weak after three rounds, keep it and say so on the page. Do not hide it.
- Options differ in design (shape, build, age, material, mood), never only in colour.
- Keep the chat small: read only what you need, send long output to a file, finish and show one asset before starting the next. If you run low, stop after a finished asset and list what is left.
- Draw only the finished build. The half-built parts and outlines are cut from the chosen one later, so keep each material (logs, leaves, rope, stones) on its own layer.

## What to deliver

1. One gallery page, published as an artifact titled "Beyond the Reef: camp and builds". One section per asset, in the order below: today's picture first (marked "Now"), then options 1 to 6 with big numbers, each on real game ground at game size and at three times that size, with one short line saying what makes it different. Mark your own favourite and say why in one line. Dark plain page, crisp pixels (`image-rendering: pixelated`), pictures built into the page, works on a phone.
2. A message in your thread with the link, attached to the message, asking Biscu to answer with asset name and number, such as "palm 3, boulder 5". Mixes are welcome ("body of 2, hat of 6").
3. Leave the thread open. Nothing goes into the game until Biscu picks. After the picks, a new chat draws the remaining frames, states and matching pieces and puts them in the game.

## What to draw

### 1. Campfire

Now: `art\builds\campfire_out.png` 24x24 plus `fire_low.png`, `fire_big.png`. New size: FINE, ring 36x36; flames 3 frames, about 36x30.

Ring, unburnt wood and a burning version with 3 flame frames for each option. Flames are shaped tongues in 4 tones with a pale core, not a cartoon drop.

1. Uneven beach stones, crossed sticks.
2. A dug pit with a sand rim.
3. Three long logs meeting in the middle.
4. Made in a curved piece of plane metal.
5. Tall teepee of branches.
6. Flat hearth of slabs with a cooking stick over it.

### 2. Leaf wall

Now: `leaf_wall.png` 16x24. New size: FINE, 24x36.

One wall piece. Pieces stand side by side and behind one another, so the left and right edges must join: test five in a row and an L corner. It stands on a square 24 pixels wide.

1. Woven palm leaf mats.
2. Overlapping leaf shingles.
3. Upright leaf bundles tied with vine.
4. Brushwood stuffed with leaves and moss.
5. Bamboo-like frame with leaf panels.
6. Rough mix with a scrap of plane cloth.

### 3. Log wall

Now: `log_wall.png` 16x24. New size: FINE, 24x36, same joining rule.

It must look much stronger than the leaf wall.

1. Upright logs with cut pale tops.
2. Sharpened palisade.
3. Stacked horizontal logs with notched ends.
4. Upright logs braced by a diagonal beam and rope.
5. Split half-logs, bark side out.
6. Mixed logs patched with aircraft metal.

### 4. Crafting table

Now: `crafting_table.png` 24x24. New size: FINE, 36x36.

The most used build. The top must be free enough to lay things on it.

1. Split log on two stumps.
2. A plane door laid on logs.
3. Driftwood planks lashed with rope.
4. A tree stump bench with an axe stuck in it.
5. A heavy plank table with a hanging tool rail.
6. A stone slab on crossed branches.

### 5. Chest

Now: `chest.png` 24x20. New size: FINE, 36x30, closed and open for each option.

A strong box for a group's things.

1. Plank box with rope handles.
2. A hollowed log with a lid.
3. A plane locker with rust and a new wooden lid.
4. A woven basket chest with a leather strap.
5. A suitcase reinforced with wood.
6. A low crate with stones on the lid.

### 6. Leaf stash

Now: `leaf_stash.png` 24x20. New size: FINE, 36x30.

It must be easy to walk past and still possible to find: a heap of leaves over a hollow, not a box.

1. Fallen palm fronds over a hole.
2. A bush that is slightly wrong.
3. A heap of leaf litter against a root.
4. Driftwood and seaweed heap for the beach.
5. A flat rock with leaves around it.
6. A rotten log with a dark opening.

### 7. Leaf shade

Now: `leaf_shade.png` 46x36. New size: FINE, 69x54.

A roof to sleep under. You must see who is under it, so the front is open.

1. Lean-to of palm leaves.
2. Four posts, flat leaf roof.
3. A-frame of branches.
4. Plane cloth stretched between poles.
5. Half-round of bent branches.
6. A plane wing piece on posts.

### 8. Sign and flag

Now: `sign.png` 20x22, `flag.png` 70x57. New size: FINE, 30x33 and 105x86.

One sign and one flag pole for each option, as a pair. The sign's face stays plain and light because players draw on it, and the cloth is grey because it is tinted.

1. Two planks on a post / straight branch pole.
2. A plane panel on a stick / pole from a wing strut.
3. Driftwood board hung on ropes / bent driftwood pole.
4. Bark sheet on a frame / bamboo-like pole.
5. A paddle-shaped board / pole in a stone heap.
6. A split log face / pole with crossed top and rope.

### 9. Alarms and snare

Now: `can_alarm.png` 24x16, `shell_alarm.png` 24x16, `snare.png` 20x14. New size: FINE, 36x24, 36x24 and 30x21.

Small, low and easy to miss in grass, but readable when you look. Three pictures for each option.

1. Taut line between two pegs.
2. Hung from a bent branch.
3. Low along the ground between stones.
4. Dangling from a root.
5. A clumsy, crowded one with too many knots.
6. A neat one with carved pegs.

