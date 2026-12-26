REPLACED, DO NOT BUILD (26 December). The borders come from the area plan (areas-plan/), the palms from
build-prompt-2c-new-palms.md.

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
- The palm build (palms/) makes the palms and coconuts. Check what it already did and don't build that twice.

---

PROMPT 3 OF 4: NATURAL BORDERS AND THREE PALMS

GOAL
Sand, grass, meadow and forest run into each other like in nature. The ladder of grass strips on
the sand is gone. Three different palms stand on beaches and near water. Needs prompts 1 and 2.
Plan: Claude Doc "Richer forests and biomes plan", https://claude.ai/artifact/UURVrcu9PX3tf4TTJF4ggB
Pictures: forest-plan/4-biome-edge.png and forest-plan/6-palms.png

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

WHAT IS WRONG NOW
- The ground is made of flat shapes with ruler-straight edges (island_map.gd, _build_layers).
- scenery.gd (_plan_edges) lays the grass_edge pictures along every edge, one each 30 units. They
  are drawn for an edge that faces down the screen, so on an upright edge they stack up into a
  ladder. Remove these strips and their pictures.

A. THE BORDER ITSELF
- Move the border with noise: bays and tongues about 40 to 50 units deep, small and large waves
  mixed, sometimes an island of grass in the sand near the border.
- ONE function answers "what ground is here", with the noise inside it. ground_at, the plants, the
  materials and the picture all use it, so grass never grows on what looks like sand.
- The noise fades to nothing near the sea, rivers, the lake, bridges, named places and the sector
  border. Where you can walk does not change at all in this prompt.

B. THE PICTURE OF THE BORDER
- Use corner tiles (also called dual grid or marching squares): look at the ground at the four
  corners of each tile and pick one of 16 pictures, so an edge fits in every direction.
- Tile size 16 art pixels to start. 3 variants of each picture, chosen by place, so no pattern
  shows. When two opposite corners match, always join the greener ground.
- Draw order from low to high: sand, dry grass, grass, meadow, forest floor. Each pair needs only
  its own set of tiles with see-through parts, laid over the lower ground.
- Grass over sand: blades hanging over the edge where it faces down the screen, a thin light rim
  where it faces up, a soft shade on the sand. Then a strip of lighter dry grass, and loose tufts
  that get rarer over about 100 units of sand.
- Grass to forest floor: dark fallen leaves, mixed with dots instead of a line, then ferns.
- Grass to meadow: only a dotted change of colour and more flowers.
- Dots follow a fixed pattern (ordered dithering) and stay on whole art pixels.
- Build it as one mesh per map square on the background thread that already builds squares. Only
  tiles whose corners differ are added. One picture sheet, so one draw call per square.
- The water's edge at the sea belongs to the sea plan; leave it alone. Write the tile code so the
  lake (prompt 4) can use it for its bank.

OLD ISLANDS
- Raise the saved tree layout number again. Builds, stashes, bodies and items stay, free of trees.

TESTS
- The picture and the rules give the same ground at 1,000 random places.
- What could be walked before can be walked now, and nothing more.
- All 16 corner cases exist for every pair, and neighbouring squares match at their seam.
- No grass_edge piece is left. Server and client agree.

THINGS FOR BISCU TO TEST
1. Go to West Bay, where you took your picture. Is the ladder gone?
2. Follow a border in a full circle: up, down, left, right. Does any side look wrong?
3. Do you see a pattern that repeats?
4. Walk from sand to grass to forest. Is each step natural?
5. Can you tell the three palms apart from far away?
6. Look for palms with coconuts. Can you pick every coconut you see?
7. Do the borders flicker or jump while you walk?
8. Is walking along a border as smooth as before?
