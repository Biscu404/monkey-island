WAITING, DO NOT BUILD YET (Biscu, 26 December). How biomes look and meet waits for the research in the
thread "Make every area feel recognizable". Biscu fully loves the lake
sketch (5-lake.png), so keep that look.

READ THIS FIRST (updated 25 December 2026). Where the prompt below differs, this part wins.
- FOOD IS PLENTIFUL (Biscu, 24 December). There is no food scarcity, no supply formula, no shared
  supply and no SUPPLY_SHARE. Never limit food because it is "scarce".
- START FROM the newest experimental branch: ask the coordinator which one. Older pull requests named
  below (40, 60) are already inside it. Open the draft pull request into that branch, and never merge.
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

PROMPT 4 OF 4: A LAKE THAT LOOKS ALIVE

GOAL
You recognise the Central Lake at once: willows, reeds, cattails, water lilies, duckweed and
algae on calm water with a muddy bank. Needs prompt 3 (it uses its border tiles).
Plan: Claude Doc "Richer forests and biomes plan", https://claude.ai/artifact/UURVrcu9PX3tf4TTJF4ggB
Picture: forest-plan/5-lake.png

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

THE WATER LINE
- Today the bank is a few straight lines. When the map loads, cut them into short pieces and move
  them in and out by up to 20 units with noise. Do it once, in one place, so walking, drinking,
  fishing, building and the picture all use the same line. Server and client get the same line.
- The noise is zero at bridges, fords, river mouths, the sector border and named places.
- The islet is painted as sand but counts as grass: make it grass with the same natural border and
  a mud bank. It still can't be reached without a bridge.
- Dark grass patches and ground plants from land must never lie on the water.
- If the wading build is in, its lake shallows start from this new line.

THE LOOK, FROM LAND TO DEEP WATER
1. Bank: a strip of dark mud 20 to 60 units wide, ferns, bushes, now and then a stone.
2. Edge: a thin light line that moves a little. No sea waves here.
3. Shallows, about 150 units: lighter water, mud showing through, reeds and cattails.
4. Calm middle zone, to about 350 units: water lilies, duckweed, algae.
5. Deep: darker blue-green, a few glints and soft dark shapes, nearly no plants.
The zones overlap with dots and noise. They are not neat rings.

THE PLANTS
- Willow: a wide crown, about 120 x 90, of long hanging strands that move slowly in the wind, thick
  short trunk. 8 to 12 around the shore in sector 1, some leaning over the water. It can't be
  felled and gives nothing for now. It fades around your survivor like other crowns do.
- Reeds: tall, light, with feathery tops, in groups of 5 to 20.
- Cattails: dark green with brown heads, in smaller groups between the reeds.
- Water lilies: round leaves with a notch, some with a white or pink flower, in groups.
- Duckweed: thin light green carpets with ragged edges, in quiet corners of the shore.
- Algae: soft dark green shapes under the surface.
- Three variants or more of each. Reeds, cattails and lilies move slightly with the wind.
- They are only something to look at. They never block walking, drinking, fishing or bridges, and
  give no cover.
- Leave at least a third of the shore free of reeds and cattails, in gaps of 100 units or more, so
  you can see where to drink and fish. Always free: bridges, water spots and 150 units around
  start points.
- The rivers in sector 1 get a few reeds and the same mud bank, nothing more.
- The dragonflies by the lake stay.

HOW IT IS DRAWN
- Plants on the water are part of the map square they stand in, built with it on the background
  thread. Duckweed and algae are flat and share one mesh per square.
- No screen copy, no extra viewport, no new shader that covers the screen.
- If the sea build is already in, use its way of drawing calm water instead of a second one.

OLD ISLANDS
- Raise the saved layout number again. A build, stash, body or item that would now be in the water
  stays usable: keep the old bank around it. A survivor who loads in the water is put on the
  nearest bank.

TESTS
- Drinking and fishing work along the whole walkable shore and never through plants that hide it.
- The islet can't be reached without a bridge; bridges and fords work as before.
- No land plant or tree stands on water, no water plant on land.
- Enough free shore, as written above. Server and client use the same water line.
- Old saves load and nobody and nothing is lost in the water.

THINGS FOR BISCU TO TEST
1. Walk to the lake without the map. Do you know at once that this is the lake?
2. Find a willow, a lily, a cattail, reeds, duckweed and algae.
3. Walk along the shore. Any straight line left?
4. Drink and fish at three places. Do plants get in the way?
5. Stand under a willow. Do you still see yourself?
6. Look at the islet. Does it fit?
7. Is there too much green on the water, or too little?
8. Is the lake as smooth as the beach?
