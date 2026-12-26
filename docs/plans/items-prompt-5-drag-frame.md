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

PROMPT 5 OF 6: THE DRAG FRAME

GOAL
Move a lot at once, slowly and in plain sight. Also save, or kidnap, somebody.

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

MAKING IT, 2 points, group Camp
- Hide frame: 1 hide, 2 branches, 1 rope. It doesn't wear out.
- Leaf frame: 3 palm leaves instead of the hide. Same rules, but it tears after 10 minutes of pulling
  in total; the load then lies on the ground. It shows wear after 7 minutes. Build this only if Biscu
  said yes to it in the thread. If hide isn't in the game yet, build the leaf frame first and prepare
  the hide one as one more table entry.

BIG AND SMALL
- Items get a size: small 1, big 2. Big: log, big fish, clay pot. Everything else is small. One field in
  ITEMS with a default, so that others can use it later.
- The frame has 6 places: 3 logs, or 6 small things, or a mix. Or one person, who takes all 6.
- Size changes nothing else in this prompt: hands and chests stay as they are.

PULLING
- E at a frame with a free slot: you take the poles. The slot is filled by "Pulling" and can't be used
  for anything else. The other slot keeps its item, and you may pick things up with it.
- 65% speed, 55% with a person on it. No fighting, guarding, stepping, sprinting, chopping or building.
  A hit on you makes you let go. X or Q lets go at once, without a waiting time.
- It follows behind you like something on two poles, turns with you, and doesn't go through walls,
  trees or deep water. If it is stuck you stop. It goes over bridges and through open gates.
- Loading: standing at it, R puts the selected item on it, E on something on it takes it, for anybody,
  also while someone pulls it (within reach). A log lying on the ground can be put on it with E when
  you stand at the frame with the log in reach.
- Everyone sees the real things lying on it. Food rots as usual. Nobody owns it.
- Leaving the game, dying, being knocked down or tied: you let go.

PEOPLE
- Someone knocked down, tied up or dead: E with "Lay on the frame", 2 seconds, only onto an empty frame.
  Being on it doesn't stop bleeding, knots or the call for help. They can still talk. Someone who
  gets up again rolls off. Robbing and helping work as usual.
- If dead bodies can be dragged by hand in the game already, that stays; the frame is faster.

TRACKS
- Two thin lines on sand, grass and forest floor, like the footprints of sector 1, fading out after 5
  real minutes. None on floor tiles, rock or in water. Everyone sees them. Send them as few points as
  possible, only to people near, never in the snapshot. At most 300 points per frame.

IT MUST NOT REPLACE
- The bundle of 8 logs carried by two people (friendly play plan) stays the better way for logs. Any
  wood carrier from the machines plan must know the sizes from here.

TESTS
- 3 logs fit and a fourth doesn't, 1 log and 4 small things fit, a person only on an empty one.
- Pulling fills one slot and blocks fighting; a hit lets go; nothing gets lost or doubled when two
  people take the same thing at the same moment, or when the puller leaves the game.
- It can't be pushed through a wall, a tree or a closed gate. Someone standing up is never inside a wall.
- Tracks are gone after 5 minutes, and a new player who joins sees the ones that are there.
- Two players and 5 frames in motion: write down how much more is sent per second.

THINGS FOR BISCU TO TEST (put this list in your last message, with where to stand and which keys)
1. Bring 3 logs home from the forest. Is it worth it compared to walking three times?
2. Pull it around trees and through a gate. Does it feel heavy or annoying?
3. Knock a friend down and drag them away. Then let them save you like that.
4. Follow someone's tracks. Are 5 minutes right?
5. Is 65% speed fair for what it carries?
