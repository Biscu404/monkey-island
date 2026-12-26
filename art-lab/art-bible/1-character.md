# Beyond the Reef: 8 survivors to pick from

You draw options for Beyond the Reef, a multiplayer survival game on a tropical island (Godot, angled top-down pixel art). Biscu, who makes the game, will pick from your options and is a very harsh critic. You only draw options; you do not put anything into the game. This batch is the player character, the most looked-at and hardest drawing in the game. Take your time on it.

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
- Work only in `D:\Monkey Island\art-lab\1-character\` (create it). Change no file of the game, no branch, no commit, no pull request. Other chats are using `D:\Monkey Island` and its worktrees: read there, never write. The newest art and code are in `D:\Monkey Island\.claude\worktrees\overnight` (if it is gone, use `D:\Monkey Island`).
- Draw with Aseprite scripts, no window: `D:\aseprite\build\bin\aseprite.exe -b --script yourfile.lua`. `tools\plane_art.lua` and `tools\big_trees.lua` in that worktree show how the liked art was made: read the helper functions at the top of the one that fits, not the whole file. Copy what helps into your own script. Place pixels on purpose, row by row or by shaped clumps; do not stack ellipses and rectangles and call it done.
- Save the `.aseprite` source and a PNG for every option: `<asset>_<number>.aseprite` and `<asset>_<number>.png`, numbers 1 to 8.
- Order for each asset: (a) all 8 silhouettes in one flat colour, side by side; if two look alike or one cannot be recognised, redo it; (b) three-tone shading; (c) full tones, broken outline, story marks; (d) test in the game picture.
- Test picture: paste the sprite on `game-beach.png` and `game-meadow-top-half.png` with nearest-neighbour scaling (FINE x2, COARSE x3), next to the survivor already in the picture, with a simple soft dark ellipse as its shadow. Put a crop of the plane next to it at the same size. Look at the picture yourself at 100% and at 300%.
- Then judge each option as a harsh critic. Score 1 to 5: silhouette, light, material, belongs beside the plane, different from the other options. Anything under 4 is redrawn, up to three rounds. If an option is still weak after three rounds, keep it and say so on the page. Do not hide it.
- Options differ in design (shape, build, age, material, mood), never only in colour.
- Keep the chat small: read only what you need, send long output to a file, finish and show one asset before starting the next. If you run low, stop after a finished asset and list what is left.
- Draw the standing frame of all eight first and polish those. Start the animation only when all eight standing frames score 4 or more.
- Do not start from today's grids or from one shared body. Draw each silhouette new.
- Before you publish, line up all eight at game size beside today's survivor, a boar and the plane cockpit. If any looks like a toy, or if you cannot tell two apart in black, go back.

## What to deliver

1. One gallery page, published as an artifact titled "Beyond the Reef: 8 survivors to pick from". One section per asset, in the order below: today's picture first (marked "Now"), then options 1 to 8 with big numbers, each on real game ground at game size and at three times that size, with one short line saying what makes it different. Mark your own favourite and say why in one line. Dark plain page, crisp pixels (`image-rendering: pixelated`), pictures built into the page, works on a phone.
2. A message in your thread with the link, attached to the message, asking Biscu to answer with asset name and number, such as "palm 3, boulder 5". Mixes are welcome ("body of 2, hat of 6").
3. Leave the thread open. Nothing goes into the game until Biscu picks. After the picks, a new chat draws the remaining frames, states and matching pieces and puts them in the game.

## What to draw

### Today's survivor

Drawn in code, not a file: `scripts\pose.gd` (HEAD, TORSO, legs as letter grids) and the colours `SKIN` in `scripts\art.gd`. It is 12 cells wide and 17 tall at the COARSE size: a head as wide as the body and 7 of 17 rows tall, flat two-tone clothes, a thick dark outline. It is the oldest art in the game and it looks like a toy next to the plane. Draw it once from those grids as the "Now" picture.

### Fixed for all eight

- FINE size. Standing height 26 pixels from sole to top of hair, 25 to 28 allowed. Canvas 48x48, feet on row 44, middle of the feet on column 24. Same canvas for every frame.
- Faces right, turned a little toward the camera so part of the face and chest show. The game mirrors it for left.
- An adult: head 5 to 6 pixels tall, so the body is about five heads high. Shoulders wider than the head. Visible neck, elbows, knees, hands and feet. The face is two or three pixels of shadow, brow and nose. No white eyes, no smile.
- The top the person wears (shirt, vest, wrap) is on its own layer in greys and saved as `<name>_shirt.png`, because the game tints it with each player's colour. It must cover at least a quarter of the body. Show the test pictures tinted in the player pink of today (#9b7a80), and one small row in blue #5f7f9f, green #6f8a55 and ochre #b08a4a.
- Leave the forehead and the front hand free: a head band and a held tool are drawn there. Mark the hand pixel of every frame in `hands.json` as `{"option": {"frame": [x, y]}}`.
- Keep head, torso, legs, back arm and front arm on separate layers, so the later animations can reuse them.
- Must read on sand, on grass and under trees.

### Frames for each of the eight

- `idle`: 2 frames, 600 ms each: chest and shoulders move by one pixel, not the whole body.
- `walk`: 6 frames, 100 ms each: contact, down, passing, contact, down, passing. Arms swing against the legs, the feet do not slide, the body drops by one pixel on the down frames.
- `swing`: 3 frames with a stone axe: wind-up 220 ms, hit 70 ms, follow-through 160 ms. The weight moves from the back foot to the front foot.
- `crouch`: 1 frame, reaching to the ground.

Also a black silhouette of the standing frame.

### The eight

All eight are the SAME character, the normal survivor (dark short hair, plain shirt, grey trousers). There are no character classes. Options are different drawing styles and interpretations of how that one man looks, never different people, roles or body types as archetypes. (Biscu, 2026-12-25.) Number 1 (today's survivor grown up) was kept from the first round.

## The page for this batch

First a line-up of all eight standing at game size on sand and on grass. Then one section per option with idle, walk and swing playing as looping animations (GIF or canvas), the frames laid out in a row, the tinted shirts and the black silhouette.

## Later, not now

After Biscu picks, the chosen survivor needs the poses the game already has: sprint, dash, throw, wind-up, guard, step, stagger, recover, eat, reach up a palm, give, fish, break, reach to the ground, fall, knocked out, tied up, asleep, swim.
