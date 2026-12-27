BUILD PROMPT 1: THE FIRST THREE HILLS (26 December 2026)
APPROVED by Biscu, 26 December, 17:52 UTC ("Build all of them"). Sonnet builds it, in one fresh chat, on his PC. One build at a time.
ORDER: it comes right AFTER the eleven areas, PART A (areas-plan/build-prompt-1-areas-on-the-ground.md), on that branch. PART A left these four places free of trees,
landmarks and minable rocks (areas-plan/regions.json "reserved"), so no tree has to move.

GOAL
Sector 1 is flat today. Biscu played the hill mock-up and likes three kinds of height together. Build ONE of each, plus one small bank:
1. TABLE ROCK, a big red-brown rock with a flat top you can climb and build on.
2. A SOFT GREEN HILL, made only by light and shade. You walk over it.
3. A ROCKY HILL, small, with grey mossy cliffs. You climb it by its slopes.
4. A SMALL BANK, a low brown earth step you can walk over, a bit slower.
See it move: mock-up https://claude.ai/artifact/UWoeSoNngYFiTJr4q1LHL1, source elevation/mockup/build.py and page.html.
Rocky art: elevation/drafts/ (cliff_front_1..6, cliff_left/right/back, corners, slope_1, slope_side .png, painter drafts/source/height.py).
Plan: https://claude.ai/artifact/Fr69Vnx3E6dEjRJ7N6HhWR. Folder names here are project files; copy what you need into the repo.

STANDING RULES
- Read docs/working-rules.md, then docs/decisions.md. Start from the newest experimental branch (ask the coordinator). Own git worktree,
  one branch, one draft pull request into that branch, never merged by you. Test windows on --screen 1 or without a window.
- EVERY build makes the WINDOWS AND the LINUX version, the same way the newest branch does it. Update only the experimental files in
  D:\Monkey Island\experimental\ and its WHAT-TO-TEST.txt. Never a new exe name. Leave build\, the server and the friends' zip alone.
- SAVE_VERSION stays 2. PROTOCOL goes up by one: server and players must agree where the rock is.
- Food is plentiful: never limit it. Walking slower on a slope is the only cost. No action points, no damage from height.
- No strong dark outlines; it must look like one asset set. Every tree stays cuttable.
- While fixing run only the affected test. Run python tools/check.py once at the end, never inside a timeout.
  Update docs/ in the same pull request, also old lines this makes wrong.

THE ONE RULE
Rock stops you. Grass and earth slopes let you walk. There are no height levels in the code: a rocky hill is a ring of blocked ground
with openings where the slopes are, and the top is ordinary ground. It is drawn as ground, below everybody, and never shifts anyone up.
So nobody is ever hidden behind it, and people, trees and builds are sorted by their feet as today.

WHERE (plan units = map_data units, x MAP_SCALE 3.98 = world units; one second of walking = 173 world units)
  Table Rock   (10750, 12020)  outside about 870 x 430 plan units (20 s x 10 s)  27 s from the South Meadows start
  Soft hill    (7200, 11250)   about 420 x 280, fading out to nothing             39 s from the Berry Meadow start
  Rocky hill   (5750, 11850)   about 350 x 240                                    38 s from the West Bay start
  Small bank   (9950, 12350)   about 250 long, slightly curved, runs left-right     9 s from the South Meadows start
These are straight lines measured on the map data, not walked. The spots are clear of trails, wreck, food spots and starts. PART A moved the
chicken homes; the nearest are (10700, 12850) and (11550, 11900), both outside Table Rock. Still check that no animal home, chicken path target or loose thing ends up in rock.
Move a hill up to 60 plan units if something is in the way, but stay inside its reserved oval, and say so in the pull request.
Biscu wants Gold Plains nearly flat. Table Rock is its ONE exception; the small bank is a small variation. Add nothing else there.
Each hill stands in its area's ground colour from PART A (area table). Never write a ground colour into the hill code; the red-brown earth part around Table Rock is already there.

BUILD
1. ONE GENERATOR. tools/gen_hills.py (fixed seeds, so it gives the same result every time) makes the pictures into art/hills/ and the shapes into
   scripts/hills_data.gd: for each hill its blocked outlines, slope outlines, slow outlines and picture place. Picture and rule
   come from the same shapes, so what looks like rock is what stops you. Coarse art pixel = 2 world units, drawn like the ground.
   The mock-up's Table Rock takes about 4 s to cross: make it bigger by redrawing it at the new size, never by stretching the picture.
2. BLOCKING. In sector 1 only (islands/sector1_island.gd data()), island_map.gd adds the blocked outlines to `blocks`, so walking, dash, knockback,
   animals, bots, scenery and building all obey through natural_ground/walkable. Don't write a second check.
   - Rock ring at least 80 world units wide EVERYWHERE, also at the back: the longest weapon reaches 74 and using things 60, so
     nobody hits or grabs through rock. The slope mouths are the only places where top and bottom fight each other.
   - Outlines without sharp notches, so you slide along the rock and never get stuck.
3. SLOPES. Two per rocky hill, on different sides, about 100 to 120 world units wide, about 200 long. Table Rock: one at the
   front left of the middle, one on the right side, as in the mock-up. Animals, bots and dragged bodies can use them.
4. THE SLOW STRETCH (Biscu's wish). tune.gd: SLOPE_PACE := 0.6. Ground marked slow multiplies walking and sprinting by that, up and down alike,
   on the server, next to _move_mult in world.gd. It's a short stretch you feel, not a long wait:
   - small bank: a strip about 60 world units deep along the step, about half a second at normal pace, a second with the slowdown;
   - slopes: only the steep middle, about 100 of the 200 world units.
   - RULE (Biscu, 26 December 17:49 UTC): EVERY ridge and bank slows you while you cross it, the inland ones and the ones at the water's edge.
     So a bank from the generator always brings its slow strip with it; nobody can add a bank without one. This build has one bank (inland).
     The banks along the coast, rivers and lake come in a later build and follow the same rule.
   The soft hill has no slow stretch. Step (dodge) and knockback keep their speed. Leave sound and stamina rules alone. No message, no icon.
   Check that every other speed calculation (dash length, the walk-to-target bot code, movement smoothing on the player's screen) still fits.
5. THE SOFT HILL: USE EXACTLY THE LOOK OF THE MOCK-UP NOW (Biscu, 26 December 17:49 UTC: "10 times better. It looks incredible").
   It is the part "1. soft grassy hill" in elevation/reference/approved-mockup-build.py, a frozen copy; see it move in the mock-up. Same light, shade strength, fade and
   leaning grass blades, at the size given above. Don't redesign it. Why it works, and what to keep when it moves onto the real ground:
   It has NO ground colour of its own and NO edge: two see-through pictures over the normal ground, one that lightens the upper left, one that darkens the
   lower right, both fading to exactly zero well before their border. Patches, grain, grass, the soft area
   borders and the area colours of the real ground run straight through.
   No ring, no outline, no dotted shadow band. Grass and flowers stand on it as on any ground.
   tree feet read ground_colour(p): add the hill's light there too, so tree feet match the ground they stand on. Use one function hill_light(p) for it;
   Pine Hill and Pale Ridge will need the same later (see LATER).
6. ROCK THAT READS AS HEIGHT. Light from the upper left. Soft foot shadow on the lower right, about 10 to 14 coarse pixels, see-through over the real ground
   (same way as step 5). Top about 8% lighter and drier than the ground below, by the same see-through way.
   - Table Rock: layers of red, orange and brown stone, each a bit bigger and lower than the one above, uneven blocks, grass over the rim,
     fallen stones at the foot. Its BACK was weak in the mock-up: give it a rim of stones and a lit edge so it reads as the far edge of a high place.
   - Rocky hill: the grey mossy cliffs of the drafts with natural outlines. Weak points to fix: slanted walls looked like stairs, back and sides like a ring of
     stones. Build it like Table Rock, as stacked layers, in the grey mossy stone.
   - Judge it at all three zooms and once in greyscale: some of Biscu's friends are colour-blind, so height must show by light and dark, not by colour.
   Before building steps 7 to 9, take one screenshot of each hill with a survivor beside it, at normal zoom, and compare with the mock-up. Redo weak ones first.
7. DRAWING COST. Hill pictures are drawn after the ground and before the low plants, only when in view, a few textures and no per-frame work.
   Pictures at most 2048 px wide; cut Table Rock in two if needed. The server never loads them. Show the hills as plain shapes on the zoomed-out map and on the
   players' own map paper where that draws ridges or land.
8. BUILDING. The flat top is normal ground: everything can be built there, that's the point. On slopes, slow strips and within 40 world units of a slope mouth
   nothing can be built, planted, dug or laid: make build_banned() true there (it knows only circles today) with the text "Too steep to build here.",
   and check that bridge planks, saplings and holes ask it too.
9. THINGS AND PLANTS.
   - No plant, tree, rock or loose item on blocked rock or slopes; no tree within 100 world units in front of a cliff, so crowns don't cover it.
   - Throws fly over rock. Anything that lands in rock (thrown or dropped items, logs, feathers, a body) goes to the nearest walkable ground.
   - Old saves: a survivor, item, animal or build that now lies in rock or on a slope: survivors and items move to the nearest free ground; builds there are taken down and
     their materials lie beside it. Biscu knows bases may break now. Everything elsewhere stays exactly as it was.
   - Light and sound pass through rock for now.

NOT IN THIS BUILD
Wider view from the top, hiding behind cliffs, jumping down, falling, steps at rivers, lake or coast, more hills, mountains, the volcano, new enemies or loot on the hills.

LATER, so don't build it into a corner
More hills come later: Pine Hill (12675, 13610) and Pale Ridge (6014, 10181), soft hills with trees standing on them (areas-plan/regions.json
"forest_hills"), and a low hill in Palm Coast (7650, 13900). Adding one must only need a new entry in the generator.

TESTS (add to the existing test files)
- Each rocky hill: walking straight at the rock from 16 sides stops you, both slopes lead to the top and back down.
- The ring is at least 80 world units wide all round except at the slopes. A flint spear hit and a pickup across it both fail.
- Knockback and dash never put anyone in rock.
- Crossing the bank takes longer than the same walk beside it, by the number in tune.gd; the soft hill takes the same time as flat ground.
- Building works on the top, fails on a slope with the right text. A chicken home, start point or food spot never lies in rock.
- An item thrown into rock can be picked up. An old save with a build inside the new rock loads. Outside the hills no tree has moved.
- A bot can walk from the South Meadows start to the top of Table Rock.
- Frame time at Table Rock no worse than on flat ground beside it (measure both, write the numbers in the pull request).

WHAT BISCU TESTS (put in WHAT-TO-TEST.txt and in your message, in plain words)
1. From the South Meadows start walk right and a little up for about half a minute. Do you see right away that Table Rock is high?
2. Walk up by both slopes. Do you feel the short slow part, and is it too slow, too weak or right?
3. Try to get up over the rock itself. Try to hit a friend who stands on top.
4. Build a fire and a wall on top. Try to build on a slope.
5. Walk over the small bank near the South Meadows start, up and down.
6. Go to the soft green hill in Berry Meadow. Does it look as good as in the mock-up?
7. Go to the rocky hill in Boulder Fields. Does it belong to the same game as Table Rock?
8. Look at all three hills at all three zooms.
Admin teleport helps to get there: write the three places down for him the way the admin menu needs them.

FINISH
Full check, Windows and Linux files, pull request text with screenshots, docs, then one short message: what is new, what is weak, the test list. Ask him to close the game
if the exe is in use.
