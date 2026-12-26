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

PROMPT 1 OF 6: YOUR OWN PLACE

GOAL
A real house: traps that leave you and the people you choose alone, a gate, and walls that look
connected. There is no alliance system, and this prompt must not start one.

HOW TO WORK
- Repo: https://github.com/Biscu404/monkey-island (Godot 4, GDScript, Compatibility renderer). Read
  docs/working-rules.md first, then docs/decisions.md and docs/materials-and-recipes.md if it exists.
- Plan: Claude Doc "More items to play with", https://claude.ai/artifact/3BDueWTMCpRJeyMMcnmWPt
- Start from the newest combined version: ask the coordinator which branch that is. Other threads
  change the same files. Merge the newest version again before you finish, and keep their work.
- Ask Biscu before you make a separate copy of the folder (git worktree). One branch, one draft pull
  request. Build only this prompt. Don't merge it.
- The host decides every rule. Clients only show it, and use the same checks for their hints.
- Every number is a named dial in scripts/tune.gd with a short comment. They are first guesses.
- Do NOT change SAVE_VERSION: another number throws the whole island away. New fields get a default
  when an old save loads. Raise PROTOCOL to the next free number.
- New things go through the tables that exist: ITEMS, ITEM_USE, TOOLS, RECIPES, BUILDS, WHEEL in
  tune.gd, BUILD_ART in art.gd, objects.gd. They follow the same discovery rules as the rest. Every
  new kind also stands on the small test island.
- Items are never dragged onto each other. Little text on screen: the wooden sign at the thing.
- New rules go in a new file of their own, not spread over world.gd.
- Bots must not crash on anything new. They don't need to use it, unless this prompt says so.
- Write tests for the rules first, in a new file under tests/, run by tests/selftest.gd.
  python tools/check.py must show PASS before you say anything is done. Don't wrap it in an outer
  timeout: killing it leaves its servers running. Measure the frame rate with tests/bench_perf.gd
  before and after.
- Test windows open with --screen 0 or without a window, never on Biscu's main monitor.
- Art: draw it in the game's muted pixel style with the Aseprite scripts in tools/. 1 art pixel is 2
  world units, light from the top left, one PNG per thing, listed in docs/art-list.md. Builds need the
  finished picture, an outline and one picture per part. Show Biscu a screenshot in the game.
- The only game file is D:\Monkey Island\build\MonkeyIsland.exe. Never make a second one, and ASK
  BISCU before you replace it. Don't touch the online server, the friend's zip, build\personal-map or
  build\physical-crafting. Say that the new exe can't join the online server until that is updated.
- Update docs/decisions.md and the recipe list.
- If the code has changed since this was written, keep the goal of the rule and tell Biscu what you
  adapted. If a rule can't be built as written, ask; don't guess.

TRAPS THAT KNOW PEOPLE
- Alarms, snares and gates get "knows": a list of survivor names. The owner always counts as known.
- Someone known never sets off that alarm or snare, whether walking, running or being chased. An
  alarm must not use up a rattle for them. Today Traps.walked shakes for everyone, also the owner.
- Showing: the owner stands in reach of the trap, with one other awake survivor within 60 units. Hold
  E for 1 second; the sign says "Show <name>". Several people near: the nearest one. Both get one
  line: "Ana can pass this now." No showing during a fight.
- Showing must not take E away from what it does already (muffle with moss, set, bait, take out). If
  one of those is possible, a short press does it and holding shows.
- Taking it back: the owner sets the trap again (a gate: holds E with nobody near). It then knows only
  the owner. One line says so.
- Only the owner can show. Someone who is known can't pass it on.
- Someone who stands at a trap that knows them sees "You know this one" on its sign. Nobody else can
  see who is known, and the list is not sent to other players: send each client only "I am known".
- When a survivor dies for good, their name leaves every list. A new survivor with the same name is a
  stranger. The traps of a dead owner keep working against everyone except those they know.
- Anyone can still take traps down or stuff an alarm with moss, as today. Animals: as today.

THE GATE
- 2 planks, 1 rope, 2 points, group Building. One wall square; it snaps like a wall.
- States: closed and tied (after building), closed and untied, open.
- Known people: a short E opens or closes at once. Closing ties it again.
- A stranger at a tied gate: hold E, 6 seconds, "Untying the gate". It makes a quiet noise through
  noise.gd (range about 350, a new kind "knot") every 2 seconds. Then the gate is open. Moving or being
  hit stops it. A stranger can close a gate, but it is then closed and untied: anyone opens it.
- Closed blocks walking like a wall, for people and animals. Open lets everyone through. It never
  closes on somebody standing in it.
- Breaking and burning: like a leaf wall, half the parts back. Other systems that ask "is this a wall"
  (clay, resin, cosy homes) should count a closed or open gate as a wall piece.
- If the flint knife is in the game: with it in hand, untying takes 2 seconds, but the rope is cut and
  the gate can't be tied until a rope is put in with E.

WALLS THAT CONNECT
- Today _draw_build shows the same front picture for every wall, so a wall from top to bottom looks
  like copies stacked behind each other.
- Choose the piece from the four neighbours: front (left-right), side seen from above (top-bottom),
  corner, T, crossing and end. The lowest square of a side wall shows a front end. A wall next to a
  gate or a different wall kind also connects.
- Do it for leaf walls and log walls, finished, half-built and as outline, with clay and resin smears
  and burning. The gate gets front and side pictures, closed and open.
- Work out the pieces only when a wall changes (where _index_walls runs), never per frame. Which
  squares block walking doesn't change.

TESTS
- The owner and a known person cross an alarm and a snare 10 times: nothing happens, no rattle used.
  A stranger sets it off. After setting it again, the known person sets it off.
- A known person can't show. Two strangers with the same trap: only the shown one passes.
- Death clears the name from the lists. An old save loads: every alarm knows its owner.
- The gate: open, close, untie, interrupted untying, standing in it, breaking, burning, saving.
- No client receives another player's list.
- All 16 neighbour combinations choose a piece, also between leaf wall, log wall and gate.

THINGS FOR BISCU TO TEST (put this list in your last message, with where to stand and which keys)
1. String an alarm and walk through it yourself. Then let your friend walk through.
2. Show the alarm to your friend. Is holding E clear? Then set it again and let them try once more.
3. Build a small house with a gate. Do the corners and the side walls look right?
4. Close the gate, and let your friend untie it while you listen inside.
5. Is 6 seconds too long or too short?
