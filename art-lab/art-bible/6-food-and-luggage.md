# Beyond the Reef: food, finds and luggage

You draw options for Beyond the Reef, a multiplayer survival game on a tropical island (Godot, angled top-down pixel art). Biscu, who makes the game, will pick from your options and is a very harsh critic. You only draw options; you do not put anything into the game. This batch is everything you eat, drink from, find or open. Today's pictures are 16x16, in `art\items\`, and most were made before the game had its present style.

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
- Work only in `D:\Monkey Island\art-lab\6-food-and-luggage\` (create it). Change no file of the game, no branch, no commit, no pull request. Other chats are using `D:\Monkey Island` and its worktrees: read there, never write. The newest art and code are in `D:\Monkey Island\.claude\worktrees\overnight` (if it is gone, use `D:\Monkey Island`).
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

1. One gallery page, published as an artifact titled "Beyond the Reef: food, finds and luggage". One section per asset, in the order below: today's picture first (marked "Now"), then options 1 to 6 with big numbers, each on real game ground at game size and at three times that size, with one short line saying what makes it different. Mark your own favourite and say why in one line. Dark plain page, crisp pixels (`image-rendering: pixelated`), pictures built into the page, works on a phone.
2. A message in your thread with the link, attached to the message, asking Biscu to answer with asset name and number, such as "palm 3, boulder 5". Mixes are welcome ("body of 2, hat of 6").
3. Leave the thread open. Nothing goes into the game until Biscu picks. After the picks, a new chat draws the remaining frames, states and matching pieces and puts them in the game.

## What to draw

### 1. Coconut family

Now: `coconut`, `half_coconut`, `shell`, `shell_water` and `art\things\coconut_hang.png` 4x5. New size: FINE, 24x24 for each item; hanging nut 6x8.

Half and shell share one shape. The husk is darker than the shell, with three tones each and five for the water.

1. Brown and hairy.
2. Green and fresh with one brown side.
3. Long oval, husk half torn off.
4. Dark, round, three eyes visible.
5. Cracked with a pale line of flesh.
6. Weathered grey-brown from the sea.

### 2. Fish

Now: `fish`, `big_fish`, `cooked_fish`, `cooked_big_fish`. New size: FINE, 24x24 for each item.

The raw fish are the same animals as in the new sea: #3a6070 back, #6896a6 side, #e2eee8 belly. The big one differs in shape, not only in size.

1. Slim silver fish, tuna-like big one.
2. Deep-bodied reef fish, grouper.
3. Striped fish, barracuda.
4. Needle fish, flat ray-like big one.
5. Spotted fish, big one with a high fin.
6. On a leaf or a stick, ready to eat.

### 3. Meat and crab

Now: `meat`, `cooked_meat`, `dried_meat`, `crab`, `cooked_crab`. New size: FINE, 24x24 for each item.

Raw, cooked and dried must be clear by shape as well as colour. Not a cartoon ham.

1. Meat on the bone.
2. Flat steak with a fat rim.
3. Ribs.
4. Chunks on a stick.
5. Hand-sized strips on a leaf.
6. Thick joint tied with fibre.

### 4. Berries and roots

Now: `berries`, `carrot`, `sweet_potato`, `cooked_sweet_potato`, `taro`, `cooked_taro`. New size: FINE, 24x24 for each item.

Taro and sweet potato must not be mistaken for each other: taro is round, ringed and hairy, sweet potato is long and red-violet.

1. Whole, with leaves.
2. With soil still on them.
3. Cut open to show the inside.
4. In small bunches.
5. Old and knobbly.
6. Placed on a leaf.

### 5. Pumpkin and seeds

Now: `pumpkin`, `cooked_pumpkin`, `pumpkin_seed`, `strange_seed`. New size: FINE, 24x24 for each item.

The strange seed must make people curious: they do not know what will grow.

1. Round ribbed pumpkin; seed like a dark eye.
2. Flat and wide; seed with a faint blue vein.
3. Bottle-shaped; seed with small hooks.
4. Green with orange stripes; seed shaped like a tooth.
5. Warty and pale; twisted seed.
6. Half a pumpkin; seed already sprouting.

### 6. Cans and bottles

Now: `can`, `empty_can`, `bottle`. New size: FINE, 24x24 for each item.

From the plane. No real brands and no readable letters.

1. Clean airline look.
2. Dented and rusty.
3. Labels half torn off.
4. Burnt by the crash.
5. Sand-worn, frosted glass.
6. Odd shapes: flat tin, flask.

### 7. Suitcase, bag and crate

Now: `art\debris\suitcase_shut.png` 25x14, `suitcase_open.png` 25x21, `art\things\bag.png` 18x13, `bag_open.png`, `crate.png` 10x11. New size: FINE, about 38x22, 38x32, 28x21, 28x21 and 18x18.

The first things players open after the crash. Cream, deep red and rust like the plane. Open and shut must be clear from far away.

1. Hard old suitcases, metal corners.
2. Soft bags with straps.
3. Cargo boxes with stencilled marks (no real letters).
4. Burnt and torn.
5. Overgrown and sandy.
6. Rich travellers' leather with a red stripe.

### 8. Seats and scraps

Now: `art\debris\seats.png` 31x23, `scraps.png` 25x16, `wing_sheet.png` 48x22, `burn_mark.png` 56x32. New size: FINE, about 46x34, 38x24, 72x33 and 84x48.

They lie around the liked plane: match its cloth, metal and rust exactly.

1. Torn from the floor, upright.
2. Tipped over, belts hanging.
3. Burnt to the frame.
4. Overgrown with vines.
5. Half buried in sand.
6. Used by someone: a blanket, a mark scratched in.

## Order if you run low

Coconuts, fish, suitcases, meat, then the rest.
