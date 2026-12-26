Palms with coconuts that you can cut down

GOAL
Most palms grow coconuts you can climb for: few on young palms, more on medium ones, the most on the biggest. Any of these palms can be cut down with an axe. The coconuts jiggle at every hit, fall with the palm and split open: half of them you can eat, the other half have spilled.
Food is NOT scarce in this game. Biscu removed food scarcity on 24 December 2026. Where any older note or doc says otherwise, it is wrong. Don't add a limit to make coconuts rarer.

HOW TO WORK
- Beyond the Reef (repo Biscu404/monkey-island, folder D:\Monkey Island, Godot 4.8, GDScript). Run on Sonnet 5.6, one fresh chat, one branch, one draft pull request, your own git worktree. Read docs/working-rules.md, and only the parts of the code you need. Don't merge.
- BASE: the finished branch of the chicken build ("carry sleeping chickens home"), which stands on draft PR 84. If it isn't finished and pushed, stop and say so. Aim the pull request at that branch and name it there.
- The host decides everything; clients only draw and ask. Every number here is a first guess and goes in scripts/tune.gd as a named dial.
- Don't change SAVE_VERSION or TREE_LAYOUT: no tree moves. Old saves must load. Raise PROTOCOL by one.
- Write the tests first, in tests/tree_checks.gd. While working, run only that file and old test files you touch. Run python tools/check.py once, at the end, and show PASS. Never skip a test.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- When the check passes, re-export the experimental exe in D:\Monkey Island\experimental\ and add the test list below to its WHAT-TO-TEST.txt. Never make a new, separately named exe. Leave D:\Monkey Island\build\, the online server and the friend's zip alone.
- If the code has changed, keep the goal of a rule and say what you adapted. If a rule can't be built as written, ask; don't guess. Build only this prompt.

HOW IT IS NOW (branch of PR 84)
- Ordinary palms: kind "palm" in scripts/objects.gd, grown by the "spread" rule in scripts/islands/rules.gd, kept in `solids` in scripts/island_decor.gd. Six pictures (PALMS in scripts/decor_art.gd): 0 and 1 young, 2 and 3 medium, 4 and 5 big. Stems 7, 7, 9, 9, 15 and 15 art pixels wide. Sector 1 has 3,955 of them (785 young, 1,689 medium, 1,481 big) and none has a coconut. That is the mistake to fix.
- Coconut palms: kind "coconut_palm", separate objects with one big shared stock. Only 4 in sector 1, 3 on the small test island.
- Planted palms: scripts/plants.gd, kind "palm" in T.PLANTS.
- Felling: scripts/felling.gd, T.TREE_SIZES, TREE_SIZE and trees_near/tree_at in island_decor.gd, scripts/fall_view.gd. `S.cut` remembers what is down.
- Cracking a coconut with a stone gives 2 "half_coconut". Eating a half leaves a "shell" and a "husk" (scripts/fire.gd).

1. COCONUTS ON MOST PALMS
- What a palm can hold follows from its place (the same fixed dice as the rest of the scenery), so host and clients agree without sending it:
  - young: 6 in 10 have 1 coconut, the rest none.
  - medium: 9 in 10 have 2 or 3, the rest none.
  - big: all have 4, 5 or 6.
- E at the trunk climbs and picks one, exactly as at a coconut palm today (same time, same words, same XP). An empty one says "No coconuts on this palm right now."; one that never has any offers nothing.
- An emptied palm is full again after FOOD_REFILL_HOURS, one coconut at a time. Work it out from the island's clock, don't tick thousands of palms. Save and send only palms that are not full, as changes, and all of them to someone who joins.
- You see exactly as many coconuts in the crown as can be picked. Use the existing hanging coconut picture, placed per palm look, in front of the crown, moving with the wind frame.
- The old "coconut_palm" objects, on every island, become ordinary big palms at the same spots, with the rules above. Remove their shared stocks and their lines in SECTOR_OPEN_SPOTS. Loading an old save ignores the old stocks.
- Everything that looked for the old coconut palms now looks at standing palms: parrots' seats, hiding under a crown while sneaking (medium and big), the bots' search for food (palms with coconuts in their sight), the leaves beside the trunk, the debug info.
- E at a trunk: the coconut comes first when you touch the trunk; a leaf that is closer to you than the trunk comes first otherwise.

2. CUTTING: WHICH PALMS AND WHAT THEY COST
- The width of the stem decides, as for every tree. Add two sizes to T.TREE_SIZES:
  - thin palm (pictures 0 to 3): need 24, 1 action point ("chop"), 2 logs, 3 to 4 leaves, axe wear 1, back after 3 game days.
  - thick palm (pictures 4 and 5): need 40, 2 action points ("chop_medium"), 4 logs, 4 to 6 leaves, axe wear 2, back after 5 game days.
- One survivor is enough for both. No resin. A falling palm hurts nobody.
- The leaves are the existing item "palm_leaf". Make the number of leaves part of each size; the other trees keep 2 to 4.
- Everything else is the same rule as small and medium trees, through the same code: points are taken when it falls, an unfinished cut closes up, no cutting right after a fight, chop sound mark, building XP, "Swing to chop" with its cost, falls away from whoever cut it.

3. AFTER IT FALLS
- A stump stays until the palm is back. The stump doesn't block walking. (`blocked` ignores S.cut for everything in `solids`, because a big tree's stump blocks. A palm's must not.)
- It doesn't grow back on top of a build, stash, plant or sleeping survivor: the same _room_to_grow rule.
- Leaves that lie at a palm (the "at": "palm" material spots) are gone while that palm is down, the way vines go with their tree.

4. WHAT THE COCONUTS DO WHEN YOU CUT
- At every hit the hanging coconuts jiggle: each swings a little to and fro on its own beat for about 0.3 seconds. A palm with none just shakes.
- When the palm falls, every coconut still on it falls too, hits the ground and splits open. Coconuts picked before are not there to fall.
- The host rolls for each coconut separately, 50-50 (one dial, COCONUT_SPILL := 0.5):
  - it holds: 2 "half_coconut", the same as cracking it with a stone.
  - it spills: a small splash, and only the empty coconut is left: 1 "shell" and 1 "husk", no food and no water.
- They land spread along the crown's end of the fall, on ground you can reach. Everyone sees the same result. The crack is heard only close by.
- The palm comes back with its coconuts after its days.
- An axe in your hand: a swing cuts, E still climbs for a coconut. The hint shows both.
- A planted palm isn't cut. A swing at a full grown one says: "Someone planted this palm. Hold E to pull it up."

5. HOW IT LOOKS
- Each of the six palm pictures gets: three depths of cut in the stem, a stump, and a short fall like the small trees (same steps and time as SMALL_FALL_SECS), in which the coconuts come loose, drop and burst. The standing palm keeps its wind and its look.
- Same colours as the palm has. Draw the poses in whole art pixels; the game never turns or scales a picture. tools/big_trees.lua shows how the other trees do it (Aseprite on his PC: D:\aseprite\build\bin\aseprite.exe).
- Keep it simple: a later build redraws the palms (forest-plan/build-prompt-3-biome-edges-and-palms.md). Keep stump, cuts, fall and the places of the coconuts in one record per palm look, so new pictures can be swapped in without touching rules.
- List the new art in docs/art-list.md.

6. CHECK THESE SIDE EFFECTS
- trees_near now also returns palms. Look at everything that calls it: bridges, walls and dropped things (near_trunk), the debug info, and saves from before the four tree sizes (_relay_trees).
- Where you can walk is exactly the same as before while a palm stands.
- Drawing a beach full of palms with coconuts is not noticeably slower (report the numbers): tests/bench_perf.gd before and after, same scene.

TESTS
- Each of the six pictures has the right size; one survivor fells it; points go at the fall and not before; the right logs and number of leaves drop on ground you can reach.
- A felled palm doesn't block, comes back after its days, waits for a build, and survives saving and loading.
- Its leaf spot is gone while it is down and back with it.
- Over the whole of sector 1: about 6 in 10 young, 9 in 10 medium and all big palms can have coconuts, within the numbers above. Host and client agree on every palm.
- Picking takes one from that palm only; it fills up again after its hours; this survives saving, loading and joining.
- What is drawn is what can be picked.
- With the dice fixed: a coconut that holds gives 2 halves, one that spills gives 1 shell and 1 husk and no food. A palm with 5 coconuts, 2 of them picked, drops 3. An empty palm drops none. Over many rolls about half spill.
- No "coconut_palm" is left on any island; parrots, sneaking and bots still work.
- An axe does nothing to a planted palm.
- A client that joins later sees the same palms down as the host.
- An old save loads with every palm standing.

DOCS
- docs/decisions.md: replace "Palms can't be felled yet" with these rules. Update docs/materials-and-recipes.md (logs, leaves and coconuts from palms).
- Correct every line that still says food is scarce, so no later build repeats this. Search docs/ for "scarc". At least docs/decisions.md (lines 6, 10 and 47), docs/playbook.md, docs/roadmap.md (the goal, not the history) and docs/game-doc.md. Say: "Food is plentiful (Biscu, 24 December 2026)". Leave quoted research alone. Water is a separate matter; don't change its rules.
- scripts/main.gd shows "Your plane went down. Food and water are scarce." Change it to "Your plane went down. Find food, water and each other."

THINGS FOR BISCU TO TEST
1. Walk along a beach. Do most palms have coconuts? Few on young ones, more on medium, the most on the biggest?
2. Climb a palm and pick them all. Does the picture show one less each time? Come back 6 game hours later.
3. Cut a big palm that is full. Do the coconuts jiggle at every hit?
4. Do they fall with the palm and split open? Are about half good to eat and half empty?
5. Pick a palm empty first, then cut it. Nothing should drop but logs and leaves.
6. Can you see beforehand that a thick palm costs more than a thin one? Does the point go away only when it falls?
7. Walk over the stump. Is the palm back after 3 to 5 game days, with coconuts?
8. Start at Hook Bay or West Bay. Is there enough food now? Is getting your first wood easy enough?
