Berry bushes all over the island

GOAL
Wherever you walk on grass or in a forest, there are berries a few seconds away. Biscu asked on 24 December 2026 for substantially more food and for food scarcity to be completely removed. Food is NOT scarce in this game: don't add a limit to make berries rarer.

HOW TO WORK
- Beyond the Reef (repo Biscu404/monkey-island, folder D:\Monkey Island, Godot 4.8, GDScript). Run on Sonnet 5.6, one fresh chat, one branch, one draft pull request, your own git worktree. Read docs/working-rules.md, and only the parts of the code you need. Don't merge.
- BASE: the finished branch of the palm build ("Palms with coconuts that you can cut down"). If it isn't finished and pushed, stop and say so. Aim the pull request at that branch and name it there.
- The host decides everything; clients only draw and ask. Every number here is a first guess and goes in scripts/tune.gd as a named dial.
- Don't change SAVE_VERSION or TREE_LAYOUT: no tree moves. Old saves must load. Raise PROTOCOL by one.
- Write the tests first, in tests/food_checks.gd. While working, run only that file and old test files you touch. Run python tools/check.py once, at the end, and show PASS. Never skip a test.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- When the check passes, re-export the experimental exe in D:\Monkey Island\experimental\ and add the test list below to its WHAT-TO-TEST.txt. Never make a new, separately named exe. Leave D:\Monkey Island\build\, the online server and the friend's zip alone.
- If the code has changed, keep the goal of a rule and say what you adapted. If a rule can't be built as written, ask; don't guess. Build only this prompt.

HOW IT IS NOW (branch of draft PR 84)
- "berry_bush" in scripts/objects.gd is a hand-placed object with one big shared stock. Sector 1 has only 5: Big Berry Meadow (108 handfuls), and two each at Crash Beach and South Beach (27 and 36). Most of the island has none. FOOD_PLENTY only made those few hold more. That is the mistake to fix.
- The palm build gave every palm its own small stock, worked out from its place and the island's clock, saving and sending only what is not full. Use that same code for bushes; don't write a second system.

1. WHERE THEY GROW
- Bushes grow in clumps, placed by the same fixed dice as the rest of the scenery, so host and clients agree without sending it. In sector 1 this should come to about 2,300 bushes:
  - grass: one try per 1,000 x 1,000 units, 8 in 10 succeed, 2 to 4 bushes each (about 1,350 bushes; a clump every 6 or 7 seconds of walking).
  - Big Berry Meadow: one try per 500 x 500 units, 9 in 10 succeed, 2 to 4 bushes each (about 850). It stays the richest place.
  - forest: one try per 800 x 800 units, 7 in 10 succeed, 1 to 3 bushes each (about 100).
  - sand: none. Beaches have coconuts.
- Bushes in a clump stand 45 to 80 units apart. They keep off trunks, logs, rocks, water, crossings, bare places and named places, by the same rules as the material spots. No tree, material spot or other thing moves.
- The small test island gets a few clumps by the same rule.

2. PICKING
- Each bush holds 2, 3 or 4 handfuls, by its place. E picks one, exactly as today: same time, words, XP and chance of a strange seed. Free of action points.
- An emptied bush is full again after FOOD_REFILL_HOURS, one handful at a time.
- "Picked bare" and the empty picture show only on a bush that is empty right now. Use the existing pictures berry_bush and berry_bush_empty, drawn from the same live number.
- A bush doesn't block walking, as today.
- Red berries must be easy to see from a normal zoom, so nobody mistakes a plain green bush for a berry bush. If the picture isn't clear enough, make the berries in it brighter; don't change the plain bush.

3. THE OLD BERRY SPOTS
- The hand-placed berry spots, on every island, each become a clump of 4 bushes at the same place, with 4 handfuls each. Remove their shared stocks and the berries line in SECTOR_OPEN_SPOTS. Old saves load and ignore the old stocks.
- Bots look for bushes with berries within their sight.
- Building over berries: a finished build, stash or plant within 30 units hides that bush, and it comes back when the place is free. Building isn't blocked by a bush.

4. SPEED
- Report tests/bench_perf.gd before and after, open grass and Big Berry Meadow, same window. Not noticeably slower.

TESTS
- Sector 1 has between 1,800 and 2,800 bushes. From 200 random places on grass, at least 9 in 10 have a bush within 1,400 units.
- Host and client agree on every bush and what it holds. No bush stands on sand, in water, in a trunk or on a crossing. No tree or material spot moved.
- Picking takes one handful from that bush only; it fills up after its hours; this survives saving, loading and joining.
- What is drawn (full or bare) is what can be picked.
- A bush under a build is gone and comes back.
- Bots still find and eat berries.

DOCS
- Update docs/materials-and-recipes.md and docs/decisions.md. If a line in docs/ still says food is scarce, correct it.

THINGS FOR BISCU TO TEST
1. Start at three different places and walk inland. How long until you see berries?
2. Can you tell a berry bush from a plain bush at once?
3. Pick one bush bare. Do only its own berries disappear? Are they back after 6 game hours?
4. Go to Big Berry Meadow. Does it still feel like the best place for berries?
5. Does it look natural, or like too many of the same bush?
6. Play one game day on berries and coconuts only. Is hunger still annoying, about right, or gone?
