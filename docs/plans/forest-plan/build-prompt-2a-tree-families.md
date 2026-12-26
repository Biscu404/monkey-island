READ THIS FIRST (updated 26 December 2026, after Biscu played part 1). Where the prompt below differs, this part wins.
- FOOD IS PLENTIFUL (Biscu, 24 December). There is no food scarcity, no supply formula, no shared
  supply and no SUPPLY_SHARE. Never limit food because it is "scarce".
- START FROM the newest experimental branch. On 26 December that was draft PR 94 (chopping sounds, on 93,
  92, 91 palm fixes, 90 menu). Ask the coordinator whether a newer one exists. Open the draft pull
  request into that branch, and never merge.
- KEEP what the palm fixes did, don't build it again: soft outlines on palms
  and rocks, 60% fewer coconut palms, palm feet that match the grass, rocks and fallen trees
  that block fully, some much larger patches of tall grass to hide in.
- KEEP THIS BUILD SMALL. Biscu wants to release soon. Only the trees themselves: no moved trees, no
  new forests, no palms, no vines, no change to the ground. Those have their own prompts and wait.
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

PROMPT 2A: THREE TREE FAMILIES THAT GROW UP (first, before the other prompts)

GOAL
A small, a medium and a big tree of one family look like the same tree at three ages. Biscu, 25
December, about the small and medium pale tree: "They look nothing alike... It should look like a
progression from the first one. And also it still has that ugly base. Try to find a better way to make
roots." They also want big pale trees, and trees of one family close together with some mixing.
Pictures, in the project files, folder forest-plan: 9-pale-family.png and 10-other-families.png. How the sketches were painted:
sketch-tools/grow.py and sketch-tools/g4.py. You may copy shapes and numbers from them.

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
  default when an old save loads. If what is sent changes, or server and game use the
  look of a tree for a rule, raise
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
  like one set. Put all families next to each other and a mossy rock and compare.
- Before you draw anything, check whether it was already drawn (galleries, art-lab) and use that.
- No visible branches, no black outlines, no fuzzy single-pixel noise in the leaves: clear
  clumps of leaves with a light side and a dark side.
- The pictures in the project files, folder forest-plan/, are sketches of size, shape and mood.
  Match those three things; draw the final art better than the sketch.
- Attach a screenshot of each family (small, medium, big together) inside the game to your final message.

SPEED
- The frame may not get slower than the version you start from. Measure with
  tests/bench_perf.gd before and after, same scenes, same window, V-Sync off, on Biscu's PC:
  open grass, Small Grove, and a spot full of the new trees. Report the numbers.
- Building one map square may not take more than 10 ms longer than before.

THE FAMILIES
Sizes are half the stem's width, and crown width x height, in tree pixels.
| Family | Small (half 3) | Medium | Big |
| pale | tall narrow (as now) | NEW, half 7, crown 56 x 94 | NEW, half 16, crown 100 x 142 |
| leafy | young round, twin stem | sea almond, half 8 (as now) | kapok, strangler fig (as now) |
| pine | NEW small pine, crown 26 x 48 | island pine, half 7 (as now) | NEW, half 16, crown 88 x 160 |
- Pale: the medium and the big one keep the small one's tall crown, wider in the middle and narrow at
  the top, and its light green leaves. The bark is light grey-cream with short dark marks across it,
  like a birch, on all three sizes.
- The new medium pale tree REPLACES the trumpet tree with its flat umbrella crown. The trumpet tree
  leaves the game: every trumpet tree becomes a medium pale tree in the same place.
- Pine: the small and the big one are the island pine at another age: same colour, same rows.
- Twin stem: same shape, but brown bark and the leafy family's leaf colours, so it belongs to leafy.
- Every new tree is drawn at its own size with leaf clumps of its own size, never by resizing.
- Every new tree gets everything the others have: three crowns, wind, cuts, stump, fall, shadow. The
  picture sheet must stay under 4096 pixels in both directions; make it wider if needed.
- Prices, logs, people, time to grow back: by size, unchanged. The big pale tree and the big pine play
  exactly like the kapok (two people).

ROOTS (Biscu chose "soft folds", 26 December)
- All trees of all families get the same kind of roots, also the kapok and the fig. The wide foot like a
  skirt is gone everywhere.
- Soft folds, as "roots 3" in 9-pale-family.png and in roots-3.png: the trunk widens gently over the last
  bit above the ground, about a third of its half width on each side, with 2 or 3 shallow folds of light
  and shade running up into the bark. No separate root fingers and no wide skirt.
- The bottom of the trunk is slightly round, not a flat line. A few blades of grass lap over it and a
  soft shade lies on the ground. No dark outline.
- The room a trunk takes for walking keeps following the stem, not the roots.

WHERE EACH FAMILY STANDS
- NO TREE MOVES and no size changes. Only the look of a tree depends on its place now.
- The family follows the areas of the new area plan, so no tree changes family again when that is built.
  areas-plan/area-map.png with area-map.json (always take the newest) says which area a place is in: one pixel is 40 plan
  units, the first pixel is at plan (900, 7900), each area has one exact colour, black is water or
  outside. The Pines = pine. Pale Wood = pale. All other areas, and black, = leafy. Do not use the
  seeds in regions.json: they give other borders. The borders are already wavy, so add no noise.
- Put the map in the game as small data, read once at start, with a table area -> family. Read it the
  same way on the server and in the game. Add NO forests, ground colours or moved landmarks from that
  plan: that is its own build (areas-plan/build-prompt-1-areas-on-the-ground.md), after this one.
- 85% of the trees take the family of their area, 15% one of the other two, picked by the tree's own
  place. A guess to test.
- One place decides it: _species(size, p) in scripts/island_decor.gd, from the place alone, so server
  and game agree. Fallen dry trees have no family.
- _fill_roof(): the extra leaves over a forest use the family of their place.
- Keep that table in one place: the area build will extend it.
- Small island: one of each new tree (scripts/islands/small_island.gd).

OLD ISLANDS
- Trees stand where they stood, stumps stay stumps. T.TREE_LAYOUT stays as it is, unless the code
  needs it.

TESTS
- Every tree stands in the same place with the same size as in the version you start from.
- In each family's area 75% to 95% of the trees belong to that family.
- Every size and look can be drawn standing, cut, falling and as a stump. No trumpet tree is left.
- The big pale tree and the big pine need two people and give the same as a kapok.
- Server and game agree about every tree. An old save loads unchanged.

THINGS FOR BISCU TO TEST
1. Find a small, a medium and a big pale tree. Do they look like one tree growing up?
2. The same for the pines and the leafy trees.
3. Look at the roots up close and zoomed out. Better?
4. Walk from Crash Beach to the lake. Does each area have its own kind of tree? Too mixed, too tidy?
5. Fell a big pale tree with a friend.
