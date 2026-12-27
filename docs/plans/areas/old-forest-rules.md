REPLACED, DO NOT BUILD (26 December). The forests are placed by areas-plan/build-prompt-1-areas-on-the-ground.md
(waits for Biscu's OK), with other families and without forests 8, 9, 10 and 14. Read this file only for
its rules on soft rims, clearings, start points, food spots and saved buildings. The tree families and
roots are in build-prompt-2a-tree-families.md, which is built first.

READ THIS FIRST (updated 26 December 2026, after Biscu played part 1). Where the prompt below differs, this part wins.
- FOOD IS PLENTIFUL (Biscu, 24 December). There is no food scarcity, no supply formula, no shared
  supply and no SUPPLY_SHARE. Never limit food because it is "scarce".
- START FROM the newest experimental branch: draft PR 90 plus the fixes from the thread "Fix the beach
  palms" on top of it. Ask the coordinator for its name. Open the draft pull request into that branch,
  and never merge.
- KEEP WHAT THOSE FIXES DID, don't build it again: narrower foot on the pale trees, soft outlines on
  palms and rocks, 60% fewer coconut palms, palm feet that match the grass, rocks and fallen trees
  that block fully, some much larger patches of tall grass to hide in.
- KEEP THIS BUILD SMALL. Biscu wants to release soon. No extra plants, no palm groves, no vines on
  trunks: those have their own prompts (2b and 3).
- UPDATE ONLY the experimental exe in D:\Monkey Island\experimental\ (it has its own save folder) and
  its WHAT-TO-TEST.txt. Leave D:\Monkey Island\build\, the online server and the friend's zip alone.
  Never make a new, separately named exe.
- Actions are QUICK. What limits players is action points, not waiting. Never
  build long action times. New survivors start with 70 points.
- Already in the game: campfire you feed, night, sprint (Shift), crouch (Ctrl), throwing (Z, 180
  units), seven skills and the Survival level, four sizes of trees, rocks and pickaxes, digging stick
  and holes, planting, flags, graves, settings with changeable keys, hidden recipes. Trees and rocks
  cost their points when they come down. Read docs/game-doc.md for the rest and don't build it twice.
- The game is called Beyond the Reef. Folder, repository and exe keep the old name.
- Sonnet builds, in one fresh chat, in its own git worktree, and only after Biscu has approved this
  prompt. One build at a time. Run only the affected test while fixing, and python tools/check.py
  once at the end (about 20 minutes, never inside a timeout).
- Update docs/ in the same pull request, and change old lines that the build makes wrong.

---

PROMPT 2 OF 4: SEVENTEEN FORESTS, TREE FAMILIES AND ONE BIG PALE TREE

GOAL
Between two places there is always a forest to walk through, hide in and take from, instead of
one grove in the middle. Trees of one family stand together, so every area has its own look. Biscu,
25 December: "you haven't built the small forest things"; they want areas where the pale "birch",
the normal trees or the pines are more likely, with some mixing, and they'd love big pale trees too.
Prompt 1 (four sizes of trees) is already in the game.
Plan: Claude Doc "Richer forests and biomes plan", https://claude.ai/artifact/UURVrcu9PX3tf4TTJF4ggB
Pictures: forest-plan/3-forest-map.png (forests and families), forest-plan/8-big-pale-tree.png (the
new tree) and forest-plan/2-forest-edge.png (the soft rim)

HOW TO WORK
- Repo: https://github.com/Biscu404/monkey-island (Godot 4.8, GDScript, Compatibility
  renderer). Read docs/working-rules.md first, then docs/decisions.md.
- Other threads may change the same files. Merge the newest version again before you finish, and keep
  their work.
- Your own git worktree on Biscu's PC (Biscu allowed this), one branch, one draft pull request. Build only this prompt. Don't
  merge it.
- The server decides every rule. Clients only show it.
- Numbers go in scripts/tune.gd or scripts/islands/rules.gd with a short comment. They are
  starting guesses to test, not facts.
- Do NOT change SAVE_VERSION: another number throws the whole island away. New fields get a
  default when an old save loads. If what is sent changes, or trees or ground move, raise
  PROTOCOL by one above the newest number, because exe and server must then match.
- Write tests for the rules first. `python tools/check.py` must show PASS before you say
  anything is done. Don't wrap it in a timeout: killing it leaves its servers running. Change
  an old test only when this prompt changes the rule it checks.
- Every new kind of thing also stands on the small test island.
- Update docs/decisions.md and the other docs this touches.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- If the code has changed since this was written, keep the goal of the rule and tell Biscu
  what you adapted. If a rule can't be built as written, ask; don't guess.
- When it is done, tell Biscu in a few plain lines what is new and give a list of things to
  test, starting from the list below.

HOW THE ART MUST LOOK
- Biscu asked for this art in Aseprite: extend tools/big_trees.lua and the gen scripts in
  tools/ (Aseprite on his PC: D:\aseprite\build\bin\aseprite.exe). Same muted colours, same
  angled 3/4 view and light from the top left as today.
- In the tree pictures 1 pixel = 2 world units, so a survivor is about 17 tree pixels tall. Never
  scale a picture up or down, never make one tree by resizing another.
- NO STRONG DARK OUTLINES on trees, rocks or stones (Biscu, 26 December). Edges are soft: the edge
  colour is a darker tone of the leaves or bark themselves, never near black. Everything must look
  like one set. Put the new tree next to the kapok, the trumpet tree and a mossy rock and compare.
- Before you draw anything, check whether it was already drawn (galleries, art-lab) and use that.
- No visible branches, no black outlines, no fuzzy single-pixel noise in the leaves: clear
  clumps of leaves with a light side and a dark side.
- The pictures in the project files, folder forest-plan/, are sketches of size, shape and mood.
  Match those three things; draw the final art better than the sketch.
- Attach a screenshot of the new tree and of one pale wood inside the game to your final message.

SPEED
- The frame may not get slower than the version you start from. Measure with
  tests/bench_perf.gd before and after, same scenes, same window, V-Sync off, on Biscu's PC:
  open grass, Small Grove, and the scene this prompt changes. Report the numbers.
- Building one map square may not take more than 10 ms longer than before.

WHY THERE IS SO LITTLE NOW
Only Small Grove counts as "forest" ground in sector 1: 5.3% of the land. Vines and most moss
only grow at trees on forest ground, so more forest ground brings those by itself.

THE PATCHES
- forest-plan/forest-patches.json has 17 outlines in plan units (same units as the shapes in
  scripts/map_data.gd): c = middle, r = size, family = its trees, poly = outline [[x, y], ...]. Add
  them as data to the forests of sector 1. They take forest from 5.3% to 17.8% of the land. Small
  Grove stays.
- Check them against the newest map: no patch over a start point, food or water spot, the Berry
  Meadow, the lake or the sector border. Move or trim a patch if needed and tell Biscu.
- A landmark or small oddity inside a patch stands in a clearing: no tree, bush or leaf roof within
  the distance its own rule asks for (260 units for big landmarks, 90 for small ones). Its clue
  pieces stay visible. This also holds if the landmarks come later than the forests. Positions are in
  the project files, landmarks-plan/prompt-2 and prompt-3.
- Coconut palms do not grow on forest ground. Do not add palms anywhere.
- Patches 1 to 4 get a mark "monkeys can live here" in the data. Only the mark, unless the monkey
  build (monkeys/build-prompt-1-cheeky-monkeys.md) is already in your base: then each of these four
  also gets one troop, a line in MONKEY_HOMES near the patch's rim.

THREE TREE FAMILIES
| Family | Small | Medium | Big |
| leafy | young round, twin stem | sea almond | kapok, strangler fig |
| pale (Biscu's "birch") | tall narrow, twin stem | trumpet tree | NEW big pale tree |
| pine | young round | island pine | kapok, but rare |
- Which family a forest has (numbers as on the map):
  - leafy: 1, 2, 4, 6, 10, 16 and Small Grove. Dark, closed leaf roof.
  - pale: 5, 8, 11, 13, 15, 17. Light trunks, lighter leaves, along the south and west.
  - pine: 3, 7, 9, 12, 14. Open, you see further, no extra roof leaves. Skip 4 of 5 big trees here.
- LOOSE TREES IN THE OPEN take the family of the nearest forest, so a pine wood has pines scattered
  around it. Shift the place you ask for by up to 250 units with a slow noise (about 300 units wide),
  so the areas have wavy borders and not straight ones.
- MIXING: 85% of the trees have the family of their area, the other 15% one of the other two
  families, picked by the tree's own place. Biscu likes some mixing. This number is a guess to test.
- One place decides it: _species(size, p) in scripts/island_decor.gd, from the place alone, so
  server and game always agree. HOW MANY trees of each size grow in the open does not change. Fallen
  dry trees have no family.
- _fill_roof() uses the leaves of the family too: kapok or fig in leafy, the big pale tree's leaves in
  pale, none in pine. Today it is always kapok or fig.
- Find the nearest forest fast (18 middles, or a coarse grid made once). A map square may not get slow.

THE BIG PALE TREE (the only new art)
- Checked in the code: the pale family has only small trees and the medium trumpet tree. No big one.
- One new entry in KINDS.big of tools/big_trees.lua, called "Paperbark" (a real tropical tree with pale
  peeling bark): half = 16, crown about 128 x 112, up about 118, light grey-cream bark with short dark
  marks across it like a birch, leaves in the light green of the pale family. Straight trunk, narrow
  foot, no wide roots: Biscu found the old wide foot wrong.
- It plays exactly like the kapok and the fig: two people, same points, logs, fall, stump, hurt,
  resin. Only the look is new. Anything in the code that knows only looks 0 and 1 for big trees gets
  look 2. The script makes the falling pictures, stump, cuts and shadow, as for the others.
- The tree picture sheet must stay under 4096 pixels in both directions.
- Put one on the small test island (scripts/islands/small_island.gd).

INSIDE AND AT THE RIM
- The outer 120 units are the soft rim: small and medium trees, bushes and grass, no big trees and no
  extra roof leaves, so the forest starts gradually and not like a wall.
- Use the bushes, grass and rocks that exist. They never block and never hide a thing on the ground.
- Every patch has at least 2 fallen dry trees, the four biggest at least 6.
- Leave gaps: from any side you can walk into and through each patch.
- Vines, moss, branches and other finds keep their rules and now also appear in the new patches. If the
  island gets more than 4 times as many vines as before, lower their chance.

OLD ISLANDS
- Raise T.TREE_LAYOUT so the one-time clean-up runs again. Picked
  spots that no longer exist are dropped. Builds, stashes, bodies and items stay free of trees.

SPEED TO COMPARE WITH
In a rough test in this plan, a new patch cost the same as Small Grove does today, not more, but
about twice as much as open grass. So Small Grove is the limit: no patch may be slower than Small
Grove is in the version you start from. Measure in the middle of patch 1 and patch 5.

TESTS
- Forest is between 16% and 20% of the land of sector 1.
- No patch covers a start point, water spot or the border, and each can be crossed. Landmarks in a
  patch are free of trees and leaves.
- In each family's area, inside and outside the forests, 75% to 95% of the trees belong to that family,
  and each family has at least 15% of all trees in sector 1.
- No big tree in the outer 120 units of a patch. No palm on forest ground.
- The big pale tree needs two people and gives the same as a kapok. Every tree size and look can be
  drawn standing, cut, falling and as a stump.
- Server and client agree about every tree, vine and patch.
- An old save loads with builds, stashes and survivors unchanged.

THINGS FOR BISCU TO TEST
1. Walk from Crash Beach to the lake. Do you pass enough forest? Too much?
2. Walk through a pale wood (north-west of Crash Beach), a pine wood (north-east of it) and a leafy
   forest. Does each feel like its own place?
3. Look at the loose trees between the forests. Do they fit their area? Too mixed, or too tidy?
4. Find a big pale tree and fell it with a friend. Do you like how it looks?
5. Walk slowly out of a forest. Does it thin out, or does it stop like a wall?
6. Hide in a forest while a friend looks for you. Fun, or too easy to hide?
7. Is any forest slower than Small Grove?
8. Is there still enough open ground to build?
