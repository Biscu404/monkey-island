# Beyond the Reef: the big places

You draw options for Beyond the Reef, a multiplayer survival game on a tropical island (Godot, angled top-down pixel art). Biscu, who makes the game, will pick from your options and is a very harsh critic. You only draw options; you do not put anything into the game. This batch is the places people will tell friends about: the pirate ship, the volcano, the waterfall and its cave, the mountains and the outer islands. `_reference\island-map.png` shows where they lie. None of them has real art yet. Biscu is happy with the sea water as it is now: do not redraw it.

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
- Work only in `D:\Monkey Island\art-lab\8-big-places\` (create it). Change no file of the game, no branch, no commit, no pull request. Other chats are using `D:\Monkey Island` and its worktrees: read there, never write. The newest art and code are in `D:\Monkey Island\.claude\worktrees\overnight` (if it is gone, use `D:\Monkey Island`).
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
- Water: take the colours and wave style from `liked-sea-right-half.png` wherever a scene touches the sea.

## What to deliver

1. One gallery page, published as an artifact titled "Beyond the Reef: the big places". One section per asset, in the order below: today's picture first (marked "Now"), then options 1 to 6 with big numbers, each on real game ground at game size and at three times that size, with one short line saying what makes it different. Mark your own favourite and say why in one line. Dark plain page, crisp pixels (`image-rendering: pixelated`), pictures built into the page, works on a phone.
2. A message in your thread with the link, attached to the message, asking Biscu to answer with asset name and number, such as "palm 3, boulder 5". Mixes are welcome ("body of 2, hat of 6").
3. Leave the thread open. Nothing goes into the game until Biscu picks. After the picks, a new chat draws the remaining frames, states and matching pieces and puts them in the game.

## What to draw

### 1. Sunken pirate ship

Now: a small icon on the map. New size: FINE, about 460x300 for the outside and 300x180 for one room inside.

The most wanted place of all. It lies in the cliff shallows in the north-west, half under water: the sunken half is drawn in the sea's own deep tones, broken by ripples. Two pictures for each option: outside, and one room as seen when the deck above fades away.

**How players could use it (an idea, Biscu decides):** wade or swim in at low tide, go through a dark hold with a torch, open the captain's chest together, find rum, coins and map scraps, watch the water rise while you are inside.

1. On its side, deck facing the player, masts in the water.
2. Broken in two, stern high on the rocks, bow sunk.
3. Upright and sunk to the deck, only castle and masts out.
4. Wedged between two cliffs, hanging above the water.
5. Skeleton: ribs and keel, with a room still whole in the middle.
6. Overgrown by coral and mangrove, lanterns still on the stern.

### 2. Waterfall

Now: none; the map has one where the river leaves the Northern Ridge. New size: FINE for rock, COARSE for water; about 200x240, with 4 water frames for the falling part.

The river drops from the mountains into a pool. The water falls in strands with dark gaps, foam at the foot, wet dark rock beside it. One clue must hint at something behind it.

**How players could use it (an idea, Biscu decides):** drink, fill bottles, hide your sounds in its noise, walk through it.

1. One tall narrow fall, a shadow behind it.
2. Wide curtain with a dark gap at one side.
3. Three steps with small pools.
4. Split in two by a rock shaped like a tooth.
5. Falls through a natural arch.
6. Low and roaring, with mossy ledges to walk on.

### 3. Cave behind the waterfall

Now: does not exist yet. New size: FINE, about 320x200.

Inside, seen from above with the roof gone. Dark, but with something that gives light, and the bright water curtain as the way out.

**How players could use it (an idea, Biscu decides):** a secret base or stash, a sleeping place safe from rain, wall paintings that hint at other places, a second narrow exit.

1. Glowing mushrooms around a black pool.
2. Somebody's old hideout: bed, table, empty chest.
3. Wall paintings of the island, one place missing.
4. Crystals in a cracked wall.
5. A burial place with small boats.
6. A long passage with daylight at its end.

### 4. Volcano

Now: an orange patch on the map. New size: FINE, a slope and crater scene about 480x270.

Dark rock, ash and dead trees at the foot; heat only in thin cracks, not lakes of bright lava. It must be frightening from far away.

**How players could use it (an idea, Biscu decides):** obsidian at the top for the best blades, heat that hurts if you stay, warm ground where fires last longer, a rumble that everyone on the island hears.

1. Classic crater with a red glow inside.
2. Broken open on one side, old lava flow as a path.
3. Sleeping: green crater with a hot lake.
4. Ash desert with steaming vents.
5. Black glass slopes, sharp and shining.
6. Ring of dark needles around a small burning mouth.

### 5. Mountains and cliffs

Now: grey areas with a line. New size: FINE, a scene about 480x270 with a cliff wall, a corner, a ledge and one path up.

The wall that closes off the north and east. Flat broken faces, ledges with grass, fallen stones at the foot. Draw the wall so it can be repeated without looking repeated.

**How players could use it (an idea, Biscu decides):** narrow passes to guard, ledges to climb with a rope, stones that give rare material, a view over the island.

1. Layered brown rock with ledges.
2. Grey fluted walls with green tops.
3. Black volcanic columns.
4. Pale limestone with holes and hanging plants.
5. Red-brown crags with sharp shadows.
6. Mossy rainforest walls with small streams.

### 6. Cave mouth and mountain cave

Now: a dark arch at the Windward Steps on the map. New size: FINE, mouth about 120x100, inside about 300x180.

Two pictures for each option. The mouth must pull you in, the inside must make you want a torch.

**How players could use it (an idea, Biscu decides):** shelter, ore and flint, bats that fly up and give you away, one part that only opens with rope.

1. Low crack behind hanging roots / tight passage.
2. Wide sea cave / inside pool lit from below.
3. Mine entrance with beams / tracks and a cart.
4. Skull-like rock / bones and claw marks.
5. Hole in the ground with a rope / round chamber with one ray of light.
6. Lava tube / smooth walls with red veins.

### 7. Whistling Keys

Now: small islands with geysers on the map. New size: FINE, a scene about 480x270.

Rocky islets where water shoots up and whistles. Only the islets and the water columns are new; use the sea as it is.

**How players could use it (an idea, Biscu decides):** the whistle warns before each burst, rare finds such as black pearls and ambergris, a route that is safe only between bursts.

1. Rock chimneys with holes like a flute.
2. Low black shelves with blow holes.
3. Tall needles with nests.
4. Terraces of pale mineral steps.
5. Arches joined by sand bars.
6. Green tops, undercut by the sea.

### 8. Hot springs and strange pools

Now: do not exist yet. New size: FINE, about 200x130.

Near the volcano: steam, coloured rims, warm ground.

**How players could use it (an idea, Biscu decides):** warm up at night, cook food in the hot pool, one that is poisonous and shows it by dead plants and bones.

1. Stepped pale basins.
2. One deep blue eye with orange rim.
3. Bubbling mud.
4. Steaming stream through ferns.
5. Pools in black rock with red cracks.
6. An old bath built by someone.

### 9. Mangrove and reef edge

Now: a red reef area on the map. New size: FINE for rock and coral, COARSE for trees, a scene about 480x270.

The quiet, tangled edge of the gulf: roots standing in shallow water, coral showing as shapes under the surface.

**How players could use it (an idea, Biscu decides):** hide a raft or a stash between the roots, slow walking, crabs and shells, sharks further out.

1. High arching roots, narrow channels.
2. Dead grey mangroves, clear water.
3. Coral gardens just under the surface.
4. Mud flats at low tide.
5. A sunken small boat in the roots.
6. Giant shells and sea fans.

### 10. One place nobody expects

Now: does not exist yet. New size: FINE, about 300x200.

Six different ideas for a secret that people argue about. Use the same style and no magic that glows brightly.

**How players could use it (an idea, Biscu decides):** written for each idea on the page by you.

1. A lighthouse on a rock with its lamp still warm.
2. A village of rope bridges and platforms in the giant trees, empty.
3. A sunken temple whose roof shows at low tide.
4. A crater lake with a huge stone statue under the water.
5. A second, much older plane high in the cliffs.
6. A sealed metal door in the mountain.

## Order

Draw and show the ship, waterfall and cave first. If you run low, stop after a finished place and list what is left.

## Limits

The ways to use a place are ideas for Biscu to choose from. Nothing here is decided, and nothing is built from it until Biscu says so.
