HISTORY, 25 December 2026: BUILT, experimental version (0.10). Don't build from this file. Its numbers and rules may be out of date; food is plentiful now (no scarcity, no supply formula).

---

PROMPT 1 OF 4: FALLEN, SMALL, MEDIUM AND BIG TREES

GOAL
One look tells you what a tree costs you. A new survivor starts alone with fallen dry trees and
small trees, saves up points for medium trees, and needs a second person for the big ones.
Plan: Claude Doc "Richer forests and biomes plan", https://claude.ai/artifact/UURVrcu9PX3tf4TTJF4ggB
Pictures: forest-plan/1-trees.png and forest-plan/7-small-tree-designs.png

HOW TO WORK
- Repo: https://github.com/Biscu404/monkey-island (Godot 4.8, GDScript, Compatibility
  renderer). Read docs/working-rules.md first, then docs/decisions.md.
- Start from the newest combined version: ask the coordinator which branch that is. On
  24 December main was version 0.9 and draft PR 60 was the newest build on top. Other threads
  change the same files (playtest fixes, frame drops, landmarks, sea and beaches, pickaxe, start
  points, planting, bases). Merge the newest version again before you finish, and keep their work.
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
- Only ever update D:\Monkey Island\build\MonkeyIsland.exe. Never make a second, separately
  named exe. ASK BISCU BEFORE REPLACING IT.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- Do not touch the online server or the friend's zip.
- If the code has changed since this was written, keep the goal of the rule and tell Biscu
  what you adapted. If a rule can't be built as written, ask; don't guess.
- When it is done, tell Biscu in a few plain lines what is new and give a list of things to
  test, starting from the list below.

HOW THE ART MUST LOOK
- Biscu asked for this art in Aseprite: extend tools/big_trees.lua and the gen scripts in
  tools/ (Aseprite on his PC: D:\aseprite\build\bin\aseprite.exe). Same muted colours, same
  angled 3/4 view and light from the top left as today.
- 1 art pixel = 2 world units. A survivor is 26 art pixels tall. Never scale a picture up or
  down, never make one tree by resizing another.
- No visible branches, no black outlines, no fuzzy single-pixel noise in the leaves: clear
  clumps of leaves with a light side and a dark side.
- The pictures in the project files, folder forest-plan/, are sketches of size, shape and mood.
  Match those three things; draw the final art better than the sketch.
- Show Biscu a screenshot of the new art inside the game before you ask about the exe.

SPEED
- The frame may not get slower than the version you start from. Measure with
  tests/bench_perf.gd before and after, same scenes, same window, V-Sync off, on Biscu's PC:
  open grass, Small Grove, and the scene this prompt changes. Report the numbers.
- Building one map square may not take more than 10 ms longer than before.

WHAT EACH SIZE GIVES
                 people  points   cutting  flint axe  stone axe  logs  back after   axe wear
- Fallen dry       1     none        12     4 swings   3 swings    1    5 game days     1
- Small            1     1           24     8 swings   6 swings    2    3 game days     1
- Medium           1     2           40    14 swings  10 swings    5    5 game days     2
- Big              2     3 each      96    two people  two people  24   10 game days    5 each
- The flint axe is the first, weak axe and needs no crafting table. It cuts every size, only
  slower. Two fallen dry trees give the 2 logs for the first crafting table without any point.
- One point gives 2 logs from a small tree, 2.5 from a medium one and 4 from a big one.
- Leaves: 2 to 4 from small, medium and big. Resin: 1 in 3 from small and medium. A fallen dry
  tree gives neither.
- Big: one survivor can do at most 48 of the 96, as now. 40 health to whoever stands under it.
  Small and medium trees fall away from the person cutting and hurt nobody.
- Someone alone who hits a big tree gets one short line, once per tree: "Too thick for one. Find
  someone to help."
- Keep swings as fast as they are now. No new waiting bars.

STEM WIDTH IS THE RULE (Biscu, 24 December)
- The width of the stem alone decides the size of a tree. Crown shape, height and the number of
  stems mean nothing. Half widths: small 3, medium 6 to 8, big 16 to 17. No standing tree that can
  be felled may have a stem in between. Write a test for this on the table of kinds.

THE TREES (sizes in art pixels; half width = middle of the trunk to its side, above the roots)
- Fallen dry tree, NEW: a grey, bleached trunk lying on the ground, about 55 to 75 long and 11 to
  15 thick, with a crack along it, a broken end and torn roots or a cut end with rings. No leaves.
  Some have moss. At least 4 pictures lying at different angles, none a mirrored copy only. Cutting
  leaves chips and a shorter piece, then the log lies there.
- Small tree, NEW ART: Biscu chose all three designs, mixed evenly. They follow the same rules.
  - Two pale stems from one foot, one wide, uneven, light green crown about 58 x 38, 60 high.
  - One brown stem, round darker green crown about 46 x 38, 70 high.
  - One pale grey stem, tall narrow light green crown about 30 x 52, 78 high.
  Every stem has a half width of 3. Match forest-plan/7-small-tree-designs.png.
- Medium trees:
  - Sea almond: half width 8, straight trunk, layered light crown about 98 x 84. It changes from
    a two-person tree to a one-person tree.
  - Island pine (NEW): half width 6 to 7, a tall narrow spire about 48 wide and 130 high, blue-green,
    leaning very slightly. Model: the Cook pine of the South Pacific, not a Christmas tree.
  - Trumpet tree (NEW): half width 6 to 7, pale grey ringed trunk, open umbrella crown about 72 x 56
    of big hand-shaped leaves. No visible branches.
- Big trees:
  - Kapok: trunk half width 17, buttress roots, crown about 152 x 132.
  - Strangler fig: trunk half width 16, twisted trunk, darker crown about 146 x 126.
- Each standing kind gets at least 3 different crowns, plus trunk, cut stages, stump, shadow and
  fall pictures. The bottom of every trunk meets the ground with roots, grass or a soft shadow,
  never a flat cut line. If the playtest fix for tree bottoms is already in, use that way here too.
- The OLD small tree picture goes everywhere: Biscu says it looks like it comes from another game.
  Keep the kind "small_tree" and its rules where that is easiest, but nothing may still draw the
  old picture: also check the debug menu, the small island, bridge.gd, world.gd and the falling
  pictures.

WHERE THEY GROW
- Forest ground: about 1 big, 2 medium and 2 small trees, and one fallen dry tree now and then.
- Grass: groups and lone trees as today, mostly medium and small, 1 in 6 big.
- Fallen dry trees also lie on grass near trees, and on beaches as bleached trunks without moss.
- The scenery already draws fallen logs you can't use (fallen_log_1 and fallen_log_2 in
  scripts/islands/groups.gd and sector1_island.gd). Replace them: every fallen trunk that a player
  sees can be cut.
- Big trees stand at least 210 units from each other. Medium ones at least 110 from any big or
  medium tree. Small ones at least 70 from any tree. A survivor can walk everywhere between them.
- From 95% of the inland ground of sector 1, a small tree or a fallen dry tree is at most
  8 seconds of walking away, and a medium tree at most 12. Each start point has at least 3 fallen
  dry trees within 15 seconds. Write tests for this.
- A fallen dry tree blocks like a low rock, with two or three circles along its length, and never
  closes a way through. It hides nobody.
- It comes back only when no survivor is near enough to see it appear.
- The kind comes from the place, the same on server and client, as today.

SIZES THAT ARE WRITTEN INTO THE CODE AND MUST FIT THE NEW TREES
- Blocking circle: about 32 for big, 14 for medium, 8 for small. blocked() assumes 23 is the
  fattest trunk.
- CANOPY_UP, CROWNS, CROWN_REACH, ROOF_HOLE, FALL_LENGTH, FALL_WIDTH, TREE_REACH_* (what is
  drawn near the screen edge), and the hole in the leaves around your own survivor.
- Give each kind its own values in one table instead of one number for all.
- A felled big tree leaves a hole in the leaf roof; the others don't need one.

LEAVES AND SPEED
- Big crowns painted over each other are the slowest thing in the forest. Raise the grid of the
  extra leaves without a trunk (leaf_roof) from 150 to about 190, as long as the roof of Small
  Grove stays closed. Put the roof of one map square into one mesh if that measures faster.
- Fallen dry trees use the same drawing as other things on the ground, sorted with survivors.

OLD ISLANDS
- Logs, builds, stashes and survivors stay. All trees stand again once: remove stumps, part cuts
  and falling trees that no longer belong to a tree.
- Add a saved number for the tree layout (0 when missing). When it is lower than the current one,
  do this clean-up once. The next prompts raise it again.
- No tree, standing or fallen, may be on a build, a stash, a plank, a planted plot, a dropped item
  or a sleeping body. Keep those places in the save and send them to clients, so a tree is missing
  there without a stump until the place is free.
- Anyone who loads inside a trunk can walk out.

TESTS
- Each size: people, points, swings with both axes, logs, wear and days as in the list above.
- With 0 points you can cut a fallen dry tree, and nothing else.
- A new survivor with a flint axe and 2 fallen dry trees has the logs for a crafting table.
- One alone can't fell a big tree; two can, and get 24 logs.
- The old small tree picture is used nowhere. The walking time rules above hold.
- Server and client grow the same trees, fallen ones too.
- A save from before: same builds, logs and stashes, no tree inside them, second load changes
  nothing more.
- Every start point, food spot and water spot can still be reached.

THINGS FOR BISCU TO TEST
1. Start new and alone. How long until your first crafting table? Did the fallen trees help?
2. Look at the three small trees. Do they belong in this game now?
3. Look only at the stems of ten trees. Can you tell at once which size each one is?
4. Fell one of each: fallen, small, medium. Do the logs feel right for the points?
5. Hit a kapok alone. Is the message clear? Then fell it with a friend.
6. Spend all your points, then cut a fallen tree. Is it good that this still works?
7. Walk behind and under the big crowns. Do you still see your own survivor well?
8. Look at the foot of each tree. Does it stand in the ground?
9. Load your old island. Are your builds and stashes where they were?
10. Is Small Grove as smooth as before?
