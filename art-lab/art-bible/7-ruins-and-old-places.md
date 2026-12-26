# Beyond the Reef: ruins and old places

You draw options for Beyond the Reef, a multiplayer survival game on a tropical island (Godot, angled top-down pixel art). Biscu, who makes the game, will pick from your options and is a very harsh critic. You only draw options; you do not put anything into the game. This batch is places that stood on the island before the crash. Players mostly notice them, use them to say where they are, and sometimes find a use for them. Today's markers for ruin, boat hull and crab rocks are placeholders that Biscu called garbage: do not build on them. `_reference\island-map.png` shows the island.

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
- Work only in `D:\Monkey Island\art-lab\7-ruins-and-old-places\` (create it). Change no file of the game, no branch, no commit, no pull request. Other chats are using `D:\Monkey Island` and its worktrees: read there, never write. The newest art and code are in `D:\Monkey Island\.claude\worktrees\overnight` (if it is gone, use `D:\Monkey Island`).
- Draw with Aseprite scripts, no window: `D:\aseprite\build\bin\aseprite.exe -b --script yourfile.lua`. `tools\plane_art.lua` and `tools\big_trees.lua` in that worktree show how the liked art was made: read the helper functions at the top of the one that fits, not the whole file. Copy what helps into your own script. Place pixels on purpose, row by row or by shaped clumps; do not stack ellipses and rectangles and call it done.
- Save the `.aseprite` source and a PNG for every option: `<asset>_<number>.aseprite` and `<asset>_<number>.png`, numbers 1 to 6.
- Order for each asset: (a) all 6 silhouettes in one flat colour, side by side; if two look alike or one cannot be recognised, redo it; (b) three-tone shading; (c) full tones, broken outline, story marks; (d) test in the game picture.
- Test picture: paste the sprite on `game-beach.png` and `game-meadow-top-half.png` with nearest-neighbour scaling (FINE x2, COARSE x3), next to the survivor already in the picture, with a simple soft dark ellipse as its shadow. Put a crop of the plane next to it at the same size. Look at the picture yourself at 100% and at 300%.
- Then judge each option as a harsh critic. Score 1 to 5: silhouette, light, material, belongs beside the plane, different from the other options. Anything under 4 is redrawn, up to three rounds. If an option is still weak after three rounds, keep it and say so on the page. Do not hide it.
- Options differ in design (shape, build, age, material, mood), never only in colour.
- Keep the chat small: read only what you need, send long output to a file, finish and show one asset before starting the next. If you run low, stop after a finished asset and list what is left.
- These are big. For each place draw six different designs as finished-looking pictures at true game size, but do not animate or cut them into pieces. The chosen one is worked out fully after the pick.
- Draw the survivor (a 26 pixel figure) beside every picture for scale. Doors, stairs and gaps must fit that figure.
- Everything here was made by people or nature long before the crash. It is broken, sunken in and overgrown at the foot. A place must look as if it has always stood there, not placed on top of the grass.
- Beside each option write one line: what a player sees first, and what they find when they come closer.

## What to deliver

1. One gallery page, published as an artifact titled "Beyond the Reef: ruins and old places". One section per asset, in the order below: today's picture first (marked "Now"), then options 1 to 6 with big numbers, each on real game ground at game size and at three times that size, with one short line saying what makes it different. Mark your own favourite and say why in one line. Dark plain page, crisp pixels (`image-rendering: pixelated`), pictures built into the page, works on a phone.
2. A message in your thread with the link, attached to the message, asking Biscu to answer with asset name and number, such as "palm 3, boulder 5". Mixes are welcome ("body of 2, hat of 6").
3. Leave the thread open. Nothing goes into the game until Biscu picks. After the picks, a new chat draws the remaining frames, states and matching pieces and puts them in the game.

## What to draw

### 1. Old abandoned camp

Now: `art\landmarks\old_camp.png` 112x76. New size: FINE, about 180x120.

Really old: canvas rotted to strips, ferns growing through the fire ring. Someone lived here for years.

**How players could use it (an idea, Biscu decides):** search it once for something useful, light the old fire ring, read the marks somebody left, sleep under what is left of the roof.

1. Fallen tent, cold fire, a chair facing the sea.
2. A lean-to with hundreds of tally marks on a post.
3. A raft that was never finished.
4. A camp dragged apart, things in a line toward the trees.
5. A neat camp, everything in place, covered in moss.
6. A shelter in the ribs of an old boat.

### 2. Pirate camp ruins

Now: only a small square marker, `art\things\mark_ruin.png` 40x36. New size: FINE, about 240x160.

On the map at the edge of the Great Forest: a wooden fort long after its people left.

**How players could use it (an idea, Biscu decides):** an old workbench everyone may use, a gate that can be repaired by several players, a lookout, a strongbox that needs two people.

1. Broken palisade ring with one standing tower.
2. Stone walls and a wooden gate hanging from one hinge.
3. Huts around a burnt mast used as a flag pole.
4. Cannons pointing inland, not at the sea.
5. A fort eaten by one giant tree.
6. Half dug into the hillside, dark doorway with beams.

### 3. Stone ruin

Now: the same marker. New size: FINE, about 160x130.

Much older than the pirates: big fitted stones, worn carvings, roots in the joints. Not bricks, and not copied from one real culture.

**How players could use it (an idea, Biscu decides):** steps to a view, a stone that turns when several players push, rain water in a carved basin, a floor with one loose slab.

1. Stairs that end in the air.
2. A doorway with nothing behind it.
3. A low stepped platform with an altar.
4. A row of leaning pillars, two fallen.
5. A sunken round court.
6. A wall with a huge half-buried face.

### 4. Boat hull on the beach

Now: `art\things\mark_hull.png` 58x34. New size: FINE, about 110x70.

A small wooden boat, not the pirate ship.

**How players could use it (an idea, Biscu decides):** shelter from rain, planks to take once, a hiding place.

1. Ribs standing in the sand.
2. Upside down, propped up as a roof.
3. Bow sticking up out of a dune.
4. Split in half, the halves apart.
5. Burnt.
6. An overgrown dugout canoe.

### 5. Crab rocks

Now: `art\things\mark_crabs.png` 40x30. New size: FINE, about 90x60.

Where crabs live: wet dark rock, holes, small pools. Same stone as option styles in batch 2 (`art-lab\2-beach-rocks-water`, if it is finished).

**How players could use it (an idea, Biscu decides):** crabs come out at night, small pools hold shells and stranded fish.

1. Flat shelf full of holes.
2. Boulders around one tide pool.
3. A ridge like a spine.
4. Stacked slabs with dark gaps.
5. Coral rock, pale and sharp.
6. A rock with an arch and seaweed.

### 6. Lone tree

Now: `art\landmarks\lone_tree.png` 210x184. Cartoon branches. New size: COARSE, about 210x190.

A landmark to meet at. Trunk and bark as in the new trees, no thin branches visible.

**How players could use it (an idea, Biscu decides):** a hollow to leave things for others, marks carved in the bark, a place to climb and look out.

1. Leaning over, wide flat crown.
2. Lightning-split, half alive.
3. Strangler fig with hanging roots.
4. Hollow trunk big enough to stand in.
5. Very old and wide, roots like walls.
6. Bent by the wind like a wave.

### 7. Lookout

Now: does not exist yet. New size: FINE, about 90x150.

A high place somebody built to watch the sea.

**How players could use it (an idea, Biscu decides):** climb it and see further, light a signal fire that others notice, repair its missing ladder.

1. Rope ladder to a platform on a trunk.
2. Leaning tower of driftwood and ship planks.
3. Stone cairn tower with an iron fire basket.
4. A ship's crow's nest set on land.
5. Platform on a rock needle with a rope.
6. A fallen tower you can walk along.

### 8. Old crossings

Now: rivers use plain planks and `art\things\post.png` 8x17. New size: FINE, about 200x90.

The map has natural bridges: a fallen giant log and rock steps. Rivers must look crossable there. Not built by pirates.

**How players could use it (an idea, Biscu decides):** a narrow place to meet or be stopped, a log that can be slippery in rain.

1. Huge mossy log with worn footholds.
2. Rock steps with foam between them.
3. Two trunks fallen together with roots at the end.
4. Living roots grown across the water.
5. A split log, the middle under water.
6. A flat boulder jam with driftwood caught in it.

### 9. Things left by a lost expedition

Now: do not exist yet. New size: FINE, about 140x100.

From decades ago, between pirates and the plane. It asks who came here and why they left.

**How players could use it (an idea, Biscu decides):** a dead radio that crackles at night, a map with one place scratched out, tools that need repair.

1. Weather station with a turning vane.
2. Canvas laboratory with specimen jars.
3. Radio mast fallen across a hut.
4. Field camp with numbered posts leading away.
5. A metal container with its door bent open from inside.
6. A small jeep swallowed by vines.

## Not in this batch

The twelve landmarks already planned for the start area (stone heads, giant hand, shoe tree, straw man, sun stones, standing boat, lonely door, split egg, red pool, mushroom ring, shark jaw, stone arch): do not repeat those ideas. The whale skeleton stays as it is.
