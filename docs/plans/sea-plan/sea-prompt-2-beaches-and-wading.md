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

PROMPT 2 OF 4: BEACHES WITH WAVES, WET SAND AND WADING

GOAL
The beach looks alive, you can read the depth of the sea from its colour, and you can walk
into the shallows, a little slower with every step. Pillar: a world worth exploring. Plan: Claude Doc "Sea, beaches and
fishing plan", https://claude.ai/artifact/1GSmykUPgaSxAJybd1egNN

HOW TO WORK
- Repo: https://github.com/Biscu404/monkey-island (Godot 4.8, GDScript, Compatibility
  renderer). Read docs/working-rules.md first, then docs/decisions.md.
- Start from the version that joins all builds of 25 December (campfire, sprint, night,
  skills part 1, flags, graves, planting, washing ashore, tree sizes). Ask the coordinator
  which branch that is. If it doesn't exist yet, stop and say so.
- While fixing, run only the tests you touch. Run the full check once, at the end.
- Biscu dislikes extra UI. Show things in the world with animation, not with text or icons.
- One branch, one draft pull request. Build only this prompt.
- The server decides every rule. Clients only show it.
- Numbers go in scripts/tune.gd with a short comment. They are starting guesses to test.
- Do NOT change SAVE_VERSION: a different number throws the whole island away. New fields
  get a default when an old save loads. If what is sent between server and players changes,
  raise PROTOCOL by one above the newest number.
- Write tests for the rules first. `python tools/check.py` must show PASS before you call
  anything done. Change an old test only when this prompt changes the rule it checks.
- Update docs/decisions.md and the other docs this touches.
- Only ever update D:\Monkey Island\build\MonkeyIsland.exe. Never make a second,
  separately named exe. ASK BISCU BEFORE REPLACING IT.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- Do not touch the online server or the public download.
- If the code has changed since this was written, keep the goal of the rule and tell Biscu
  what you adapted. If a rule can't be built as written, ask; don't guess.
- When it is done, tell Biscu in a few plain lines what is new and give a list of things
  to test.

EXAMPLES TO START FROM (project files, folder sea-plan/)
- beach-before-after.gif: Biscu loves this look ("the best pixelated water I've ever seen").
  Match it exactly. If it has to be simplified for speed, show Biscu first.
- sea-example.gdshader: the shader that made it, a throwaway test inside the real game.
- shore-distance-example.py and geo.py: how its shore picture was calculated.
They are examples, not finished code. Copy what is good, clean it up, test it.

THE SHORE PICTURE
- A tool in tools/ makes one small picture per island (sector1 and small): for each square
  of 32 units, how far it is from the coast (plus = sea, minus = land), and how wide the
  sand is there. It is made once and stored in the repo, never at start-up. The server
  loads it too.
- Smooth it a little so corners of the coast become round. Sheltered bays get wider
  shallows: a list of [place, radius, times] in tune.gd, starting with Hook Bay 1.7 and
  West Bay 1.4.
- One function gives the depth at a point: "land", "wade", "swim" or "deep". Wade: 0 to 350
  units from the coast. Swim: 350 to 1,750. Deep: beyond. Server and clients use this same
  function, so nothing about depth is sent.

THE LOOK
- Replaces the plain sea tile, the pale band along the coast and the hard white shore line.
  The existing water tile stays as the small ripples.
- Ragged coast instead of straight lines. Waves run up the sand quickly and slide back
  slowly, about every 5 seconds, not everywhere at once. Foam on their front edge, a thin
  line of foam left at the highest point.
- Sand under and just above the waves is darker, and dries until the next wave.
- Where the sand is narrow the waves run up less: at most 45% of the sand's width and never
  more than 46 units. They never wash over grass.
- Swell rolls in and breaks near the beach.
- Three clear colours: pale turquoise, teal, dark blue, with dithered edges between them.
- Everything is snapped to art pixels (1 art pixel = 2 units) and moves about 10 times a
  second, so it stays pixel art. Colours fit the island: lively, not neon.
- Shells, seaweed and pebbles that now lie where waves reach move up the beach, except some
  seaweed. Material spots and item places stay where they are.
- Footprints in the wet strip disappear with the next wave.
- The lake and rivers keep their present look here. Another thread handles the lake's
  plants. The zoomed-out admin map shows the three depths as plain colours.

HOW IT IS DRAWN, AND THE SPEED LIMIT
- Biscu's game already has frame drops, so this must be cheap. Ground and sea each get their
  own node behind the world: ground first, then one rectangle with the sea shader, then
  everything else as now. The ground is redrawn only when the screen needs other pieces.
  The sea node is hidden when no water is near the screen.
- At most 4 texture reads per pixel. No screen copy, no extra viewport, no particles.
- Measure with tests/bench_perf.gd on Biscu's PC, before and after, same scenes, V-Sync off:
  a beach full of sea, and a forest. The beach may take at most 0.3 ms longer per frame. The
  forest may not get slower. Also compare a small and a large window. If it is too slow,
  simplify the shader. Report the numbers.
- Setting "Waves: moving / still". Still keeps the colours and wet sand.

WADING
- Survivors can walk into wade depth from any beach. Swim depth stops them for now. The
  sector 1 border still holds.
- Keep IslandMap.walkable meaning "dry ground you can stand on": spawning, building, logs,
  animals, bots and materials use it and must stay out of the water. Add a separate check
  used only for survivors' own movement, knock-back and dodge.
- Speed falls gradually, with no step anywhere. One formula, from the distance d to the
  coast in units: speed x (0.25 + 0.75 * exp(-d / 460)). That is 100% at the edge, 92% at 50,
  85% at 100, 74% at 200, 60% at 350. Lake and rivers use the same formula. The three depths
  only decide what you can do and the colour of the water, never the speed.
- The distance comes from the shore picture, blended between its squares so that it is
  smooth. That is one lookup per survivor per step, on the server and in the player's own
  prediction with the same function. Measured: 0.4 millionths of a second per lookup. Nothing
  is drawn or sent for it.
- Sprint works in wade depth and is slowed in the same way. Dodge shortens with the same
  formula. Fighting, fishing, picking up and eating as normal.
- The body sinks gradually too: the water hides the feet at the edge and reaches the hips at
  350 units, with a small ring and splashes. Each player's game works this out from the
  position.
- Steps in water are heard at twice the range of steps on land.
- Lake and rivers: the first 80 units from the bank are wade depth, the rest is closed.
  Measure from the lake's shared water line if the lake build (project files
  forest-plan/build-prompt-4-the-lake.md) is already in; it moves that line by up to 20
  units. Reeds and lilies never block walking or fishing.
  Fords, bridges and the lake islet work as before: check that the islet still can't be
  reached without a bridge.
- Bridges: you get onto planks over water only at a support, from land or from the water.
  Planks block waders like a low wall. They must never trap anyone.
- Building: not in water and not where waves reach, except planks and supports. Things built
  there earlier stay.
- Dropped items stay on the bottom, tinted, and can be picked up.
- Fainting in the water: when a survivor is knocked down or collapses in it, their screen
  fades to black in half a second. The body drifts to the nearest dry sand in 2 to 4 seconds,
  whatever the distance; others see it drift. Then the colour comes back slowly, lying on the
  beach. They are still knocked down or collapsed there, with the time left they had, and can
  be helped or finished as on land. Nobody can touch them while they drift.
- A sleeping or dead body drifts ashore in the same way. A dead player's screen stays black
  until the usual death screen. Someone who left the game in the water wakes up on the beach.
- With empty hands and nothing else in reach, E at the sea drinks seawater: 10 health lost
  and thirst runs twice as fast for one game hour. The prompt says "E: drink seawater (bad
  idea)". The lake stays good to drink.

TESTS
- The depth function gives the right answer at known places on both islands.
- Wade depth can be walked, swim depth can't, and nobody can get around the border.
- Speed never jumps: walking out in steps of 1 unit never changes it by more than 0.3%.
- Server and player agree on the speed, so nobody is pulled back while wading.
- Spawns, animals, bots, materials, trees and logs never end up in the water.
- The islet is not reachable without a bridge. A bridge out to sea works from both sides.
- A sleeper and a knocked-down survivor end up on dry sand.

THINGS FOR BISCU TO TEST
1. Stand on Crash Beach for a minute. Do the waves and the wet sand look right?
2. Walk along the coast to Hook Bay. Any place where the water looks wrong or straight?
3. Walk slowly into the sea until you are stopped. Does it slow you down smoothly?
4. Fight someone in the shallows.
5. Drop an item in the water and pick it up again.
6. Get knocked down in the water. Does the black screen and waking on the beach feel good?
   Then leave the game while standing in the water. Where do you wake up?
7. Drink seawater.
8. Is the game slower at the beach than in the forest? Try "Waves: still" too.
